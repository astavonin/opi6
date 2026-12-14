#!/usr/bin/env python3
"""One paced 1080p30 encode session, instrumented for per-frame deadline misses.

Runs ON THE BOARD, one process per session, driven by vpu-followup.sh's `paced`
phase. Writes a JSON summary and nothing else to stdout's consumer.

Why this exists: every other table in the X2 evidence base is batch throughput --
the input is already in RAM and the encoder is fed as fast as it will take, so an
aggregate figure divided by 30 is a frame-rate EQUIVALENT, never a stream count.
This asks the other question. The source is live, so frames arrive on a real 30 Hz
clock and a frame that misses its period is visible as latency rather than being
absorbed into a shorter wall time.

Latency is measured across the encoder itself: the interval between a buffer
reaching the encoder's sink pad and the corresponding buffer leaving its src pad.
That is deliberately narrower than end-to-end -- it excludes the source and the
parser, so a miss is attributable to the engine and not to this harness.

The source is `videotestsrc`, the same element and pattern the 2026-11-11 paced
run used, which is what makes these numbers comparable to the 18-stream figure
that run produced. It is ALSO a known confound: synthesising 1080p in software
costs CPU, and past notes recorded it becoming the bottleneck beyond about 24
sessions. --no-encoder runs the identical pipeline with the encoder removed, which
measures that cost directly instead of arguing about it.
"""
import argparse
import json
import statistics
import sys
import time
from collections import deque

import gi
gi.require_version("Gst", "1.0")
from gi.repository import GLib, Gst  # noqa: E402  (must follow require_version)


def percentile(sorted_vals, q):
    """Nearest-rank percentile. No interpolation: with a few hundred samples the
    rank is unambiguous, and interpolating invents a latency never observed."""
    if not sorted_vals:
        return float("nan")
    k = max(0, min(len(sorted_vals) - 1, int(round(q * (len(sorted_vals) - 1)))))
    return sorted_vals[k]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--frames", type=int, default=300)
    ap.add_argument("--fps", type=int, default=30)
    ap.add_argument("--width", type=int, default=1920)
    ap.add_argument("--height", type=int, default=1080)
    ap.add_argument("--session", default=None, help="label for this session; default is the pid")
    ap.add_argument("--out", required=True)
    ap.add_argument("--no-encoder", action="store_true",
                    help="source and caps only, encoder removed: measures what the "
                         "pacing source alone can hold")
    args = ap.parse_args()
    session = args.session or str(__import__("os").getpid())

    Gst.init(None)
    caps = (f"video/x-raw,format=NV12,width={args.width},height={args.height},"
            f"framerate={args.fps}/1,colorimetry=bt709")
    src = (f"videotestsrc is-live=true pattern=smpte num-buffers={args.frames} "
           f"! {caps}")
    if args.no_encoder:
        desc = f"{src} ! identity name=probe ! fakesink sync=false"
    else:
        # output-io-mode=mmap and the forced bt709 both come from the 2026-11-11
        # run: the driver rejects GStreamer's bt601 default outright.
        desc = (f"{src} ! v4l2h264enc name=probe output-io-mode=mmap "
                f"! h264parse ! fakesink sync=false")

    pipeline = Gst.parse_launch(desc)
    elem = pipeline.get_by_name("probe")
    sink_pad = elem.get_static_pad("sink")
    src_pad = elem.get_static_pad("src")

    state = {
        "in_times": {},          # pts -> monotonic time in
        "order": deque(),        # fallback when pts is not preserved
        "lat": [],
        "out_times": [],
        "pts_hits": 0,
        "order_hits": 0,
        "first_in": None,
        "last_out": None,
    }

    def on_in(pad, info):
        buf = info.get_buffer()
        now = time.monotonic()
        if state["first_in"] is None:
            state["first_in"] = now
        pts = buf.pts
        if pts != Gst.CLOCK_TIME_NONE:
            state["in_times"][pts] = now
        state["order"].append(now)
        return Gst.PadProbeReturn.OK

    def on_out(pad, info):
        buf = info.get_buffer()
        now = time.monotonic()
        state["last_out"] = now
        state["out_times"].append(now)
        pts = buf.pts
        # Exactly one entry leaves `order` per output buffer whichever path
        # matches, so the fallback stays aligned even when pts carries through.
        t_order = state["order"].popleft() if state["order"] else None
        t_pts = state["in_times"].pop(pts, None) if pts != Gst.CLOCK_TIME_NONE else None
        if t_pts is not None:
            t_in = t_pts
            state["pts_hits"] += 1
        elif t_order is not None:
            # No B-frames are configured, so output order is input order and the
            # oldest unmatched input is this buffer's. Counted separately so the
            # report says which matching path produced its numbers.
            t_in = t_order
            state["order_hits"] += 1
        else:
            return Gst.PadProbeReturn.OK
        state["lat"].append((now - t_in) * 1000.0)
        return Gst.PadProbeReturn.OK

    sink_pad.add_probe(Gst.PadProbeType.BUFFER, on_in)
    src_pad.add_probe(Gst.PadProbeType.BUFFER, on_out)

    loop = GLib.MainLoop()
    result = {"error": None}

    def on_msg(bus, msg):
        if msg.type == Gst.MessageType.EOS:
            loop.quit()
        elif msg.type == Gst.MessageType.ERROR:
            err, dbg = msg.parse_error()
            result["error"] = f"{err.message} | {dbg}"
            loop.quit()
        return True

    bus = pipeline.get_bus()
    bus.add_signal_watch()
    bus.connect("message", on_msg)

    t0 = time.monotonic()
    if pipeline.set_state(Gst.State.PLAYING) == Gst.StateChangeReturn.FAILURE:
        result["error"] = "set_state(PLAYING) failed"
    else:
        # Bound the run: a wedged session must report a wedged session, not hang
        # the whole sweep. One frame period of slack per frame, plus 10 s setup.
        GLib.timeout_add_seconds(int(args.frames / args.fps * 2) + 10, lambda: (loop.quit(), False)[1])
        loop.run()
    pipeline.set_state(Gst.State.NULL)
    wall = time.monotonic() - t0

    lat = sorted(state["lat"])
    period_ms = 1000.0 / args.fps
    gaps = [(b - a) * 1000.0 for a, b in zip(state["out_times"], state["out_times"][1:])]
    out = {
        "session": session,
        "mode": "no-encoder" if args.no_encoder else "encode",
        "frames_requested": args.frames,
        "frames": len(state["out_times"]),
        "complete": len(state["out_times"]) == args.frames and result["error"] is None,
        "error": result["error"],
        "wall_s": round(wall, 3),
        "expected_s": round(args.frames / args.fps, 2),
        "stream_s": round((state["last_out"] - state["first_in"]), 3)
                    if state["first_in"] and state["last_out"] else None,
        "lat_p50_ms": round(percentile(lat, 0.50), 1),
        "lat_p95_ms": round(percentile(lat, 0.95), 1),
        "lat_p99_ms": round(percentile(lat, 0.99), 1),
        "lat_max_ms": round(max(lat), 1) if lat else None,
        "lat_mean_ms": round(statistics.fmean(lat), 1) if lat else None,
        "miss_33ms": sum(1 for v in lat if v > period_ms),
        "miss_100ms": sum(1 for v in lat if v > 100.0),
        "miss_1000ms": sum(1 for v in lat if v > 1000.0),
        "max_out_gap_ms": round(max(gaps), 1) if gaps else None,
        "gaps_over_100ms": sum(1 for v in gaps if v > 100.0),
        # Which matching path produced the latencies above. A run dominated by
        # order_hits is still valid -- no B-frames -- but the reader should know.
        "matched_by_pts": state["pts_hits"],
        "matched_by_order": state["order_hits"],
    }
    with open(args.out, "w") as f:
        json.dump(out, f)
    json.dump(out, sys.stdout)
    sys.stdout.write("\n")
    return 0 if out["complete"] else 1


if __name__ == "__main__":
    sys.exit(main())
