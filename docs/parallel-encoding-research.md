# Parallel encode and decode on the CIX P1 VPU

One VPU, several simultaneous sessions. Started as a list of questions modelled on the Rockchip RK3588 pattern, expecting it not to port. It ports.

**The measurements that were here are superseded.** The current record is the X2 fact contract, which re-ran everything through Arm's reference applications on a quiet board with digest-checked completion and repeated draws. What survives below is the input-side work and the RK3588 comparison, neither of which that page covers.

> **Retracted 2026-11-26, and again 2026-11-30.** This document previously stated that parallel decode does not work, that an encode beside a decode wedges it permanently, and that network-in-then-re-encode was therefore blocked. All three were false. They were facts about the GStreamer V4L2 path, not the VPU: 16 concurrent decodes complete byte-identically, decode runs alongside encode, and the board transcodes. The published throughput figures (537 fps, 1.11 Gpixel/s, 18-at-rate) came from a single unrepeated run on a busy board and are also withdrawn. **Do not cite numbers from this file.** The mechanism behind the GStreamer failure is still not established — two successive explanations here were wrong, which is why none is offered now.

The engine is `MVE_v52_v76`, a family bucket in the driver's `enum mvx_hw_id`, not a part number. There is no "Linlon V8"; this file used to say otherwise.

## Input is the constraint, not encode

Encode capacity is generous and capture is not. Nothing in the superseded measurements touched a camera — the encoder was fed from RAM — so the useful shape is **one source fanned out to many encoders**, which needs no extra capture bandwidth and no decode. That covers ABR ladders and record-while-streaming. Many independent cameras is a capture problem this work says nothing about.

| Source | State on this board |
|---|---|
| MIPI | Panics the kernel in the vendor ISP driver — 4 of 10 runs reset the board. Capped at 1080p; `isp_app -s 0` serves one sensor |
| USB / UVC | Reliable where MIPI is not — 10 of 10 — but bandwidth-bound |
| Network in, then re-encode | Works. The decode serialisation this table used to cite does not exist |

## Zero-copy input works, but the wrong knob fails silently

The long-standing note that `output-io-mode=dmabuf` "hangs every time" is specific to the MIPI/ISP source, not a property of the encoder. Fed from USB, the encoder imports dmabuf fine.

| `output-io-mode` | What the allocator actually did |
|---|---|
| `dmabuf` (enum 4) | **silently fell back to mmap** on every pool — the pipeline completes and proves nothing |
| `dmabuf-import` (enum 5) | genuinely imported: `v4l2h264enc0:pool0:sink -> dmabuf`, pipeline clean |

Verify with `GST_DEBUG=v4l2allocator:5` and read the `allocated N <mode> buffers` lines. A dmabuf pipeline that merely exits 0 is not evidence; GStreamer downgrades without warning.

## What a USB camera can and cannot feed

Logitech C920, a **USB 2.0 device** — it negotiates 480 Mbps whichever port it uses, so moving it to a 10 Gbps port changes nothing.

| Path | Verdict |
|---|---|
| YUYV 640×480@30 straight into the encoder | Works, no conversion — the encode node accepts `YUYV` and `UYVY` on its OUTPUT queue |
| YUYV at 720p or 1080p | No 30 fps interval offered; USB 2.0 bandwidth is the limit |
| MJPEG 1080p30 | The only 1080p30 option, and it needs JPEG decode first — the broken side. Software `jpegdec` works and costs CPU |
| Camera's native H.264 (`uvch264src`) | Already encoded; nothing for the VPU to do |
| One camera → `tee` → 4 encoders | Works. Four identical outputs from one 1080p30 MJPEG capture |

## The RK3588 pattern ports; its mechanism does not

RK3588 runs up to twenty-one concurrent encode sessions on one core, multiplexed below userspace. This board does the same thing. The concurrency model carries over whole — the original expectation here, that it would not, was wrong. What differs is every mechanism underneath.

| | RK3588 | CIX P1 | Ports? |
|---|---|---|---|
| Many sessions on one engine | up to 21 | 24 concurrent encode, 16 concurrent decode, all completing | **yes** |
| Who multiplexes | the kernel's `mpp_service` | the driver's own scheduler at `amvx_dev0/sched`, below the V4L2 M2M job queue | **yes, in shape** |
| Userspace API | Rockchip MPP — `mpp_create()` + `mpp_init()` per session | **no library at all**: `open("/dev/video1")` once per stream | no — and simpler |
| A "session" is | an MPP context | an open M2M file descriptor with its own queues, holding one of four LSIDs or queued behind them | no |
| Zero-copy input | import the capture dmabuf as `MPP_BUFFER_TYPE_DRM` | `output-io-mode=dmabuf-import`, verified from USB; the MIPI/ISP source is what hangs | **yes, off the ISP path** |
| The priority-inversion fix | promote the dedicated feeder kthreads | no dedicated kthread to promote; the work runs on the shared kworker pool | no |
| Driver provenance | mainline | out-of-tree vendor BSP | no |

**There is no multiplexing layer to port, because there is nothing to write.** On RK3588 concurrency is a userspace concern. Here the kernel does it: open the encode node once per stream and the driver assigns slots and queues the overflow. One process can hold at least eight concurrent descriptors on `/dev/video1`.

The one idea that genuinely does not port is the *fix*, not the pattern. RK3588's limiter was a priority inversion — real-time userspace starving the `SCHED_OTHER` kernel threads feeding the encoder. Here there is nothing to promote: the `mvx` kernel threads are rescuers of a reclaim workqueue plus shared-pool workers, all `SCHED_OTHER` with no RT priority. If dispatch latency ever becomes the limiter, the lever is the driver's own scheduler and its timeouts.

## Reaching the encoder

| Layer | Use it for |
|---|---|
| GStreamer `v4l2h264enc` / `v4l2h265enc` | One element per stream, `tee` to fan out |
| FFmpeg `h264_v4l2m2m` / `hevc_v4l2m2m` | The same from ffmpeg. Encoders, not an hwaccel — `ffmpeg -hwaccels` does not list them |
| Raw V4L2 M2M plus `/usr/share/cix/include/mvx-v4l2-controls.h` | MPP-equivalent depth: `V4L2_CID_MVE_*` for GOP type, tiles, temporal MVP, bandwidth limit, plus the private `VIDIOC_S_MVX_QP_EPR` ioctl |
| `/usr/share/cix/bin/mvx_encoder`, `mvx_decoder` | Arm's reference applications, in `cix-vpu-test`. Canonical ioctl-level usage, and the client every current measurement uses |

V4L2 is the interface, not one option among several: no OpenMAX, no `gst-omx`. A VA-API runtime is installed but its only backend is an unrelated AMD one, and there is no `vainfo`.

Rate control reaches the driver through `extra-controls`:

```
v4l2h264enc extra-controls="controls,video_bitrate=4000000,video_gop_size=60"
```

Verify it takes effect before relying on it — the driver advertises a 500 kbps CBR default and emitted far more than that in every run, so something in the GStreamer path is not applying it.

## Operational notes

- `device` is **read-only** on `v4l2h264enc`, `v4l2h265enc` and `v4l2h265dec`; the defaults already point at the right nodes.
- Tear down with SIGINT. `kill -9` on a GStreamer pipeline leaves the device unusable until `isp-daemon` restarts or the board reboots.
- **Do not use `gst-launch -e` on a stalled decode.** `-e` forces EOS on interrupt and a wedged decoder never delivers it, so SIGINT turns one hang into two. Plain SIGINT tears it down cleanly.
- Board safety guards, including the `kernel.panic` default and the `rmmod aipu` hazard, are in the repository README under Guards.
