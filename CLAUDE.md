# CLAUDE.md

This is the **only** file in this repo written for an LLM. Everything else is for humans.

## Repo rules

- `README.md` and any doc you add is human-facing: short, scannable, tables over prose. Do not pad it, do not add agent instructions to it.
- Agent-facing context belongs here.
- **No secrets in this repo.** WiFi passphrase, account passwords and the SSH private key live outside it. Never commit them, never paste them into a doc.

## The board

`opi6` — Orange Pi 6 Plus, CIX P1 (CD8180, codename Sky1). UEFI/EDK2 in SPI flash, pure ACPI boot, root on NVMe. Reach it with `ssh opi6`; key auth only, `astavonin` has passwordless sudo, `root` by key works.

**Running now: the Orange Pi vendor image — Ubuntu 24.04 Noble, kernel `6.6.89-cix`, NetworkManager.** It replaced an Armbian install in Nov 2026. Check before trusting any older note: `uname -r` and `. /etc/os-release`.

## Gotchas that have already cost time

- **Detect a network stack by its binary, never by a directory.** The Armbian image shipped an empty `/etc/NetworkManager/` with no binary, so `.nmconnection` files written there did nothing at all. The vendor image genuinely runs NetworkManager (`nmcli` present, service active, `systemd-networkd` inactive) — so the same directory check is right by accident now and wrong again after the next reflash. Test `-x /usr/sbin/NetworkManager`.
- **Interface names are predictable, not `wlan0`.** WiFi is `wlp1s0`; Ethernet `enp97s0` and `enp49s0`, consecutive MACs.
- **Power.** 20 V PD, 65 W minimum. A 27 W supply lights the standby LED and nothing else — it never reaches PD negotiation for 20 V.
- **No fan control from the OS.** No ACPI fan object, no PWM chip, no EC, no i2c adapter. The only knob is BIOS → EC Fan Mode, already on Auto.
- **`rmmod aipu` is safe on the current driver, and panicked on our patched one.** Unloading panicked the kernel 3 for 3 while the board ran zv3.1 carrying our local devfreq patch: it let probe continue past a devfreq failure, leaving the `ERR_PTR` from `dev_pm_domain_attach_by_name()` in `opp_pmdomain`, which `sky1_npu_devfreq_remove()` only tests for NULL — so unload passed a bogus pointer to the OPP core. Upstream `85db667` nulls that field; on zv3.2 `rmmod` and `modprobe` cycle cleanly, verified 2026-12-01. The attach returns `ERR_PTR(-EEXIST)` here, never NULL, which is why the patch was fatal rather than merely wrong. Do not re-apply a warn-and-continue patch over an older base.
- **Quote NPU latency from `noe_job_infer_sync`, not from `EngineInfer.forward()`.** The wrapper quantizes every input through float64 in numpy and rescales every output inside that call, so wall time books host work against the NPU — it was 64% of our published MobileNet figure and 31% of supercombo's. `get_cur_dur()` returns the device time; `scripts/board/npu-vendor-bench.py` prints both.
- **GPU, NPU and VPU work on the vendor image, and only there.** `mali_kbase` loaded, `/dev/aipu`, `/dev/video0-9`. Mainline and Armbian have none of it: `current-arm64` binds nothing, and `edge-cix-p1` adds `panthor` for the GPU but sets `CONFIG_DRM_ACCEL is not set` and ships no Linlon codec driver.
- **MIPI capture panics the kernel — this is root-caused, not a mystery.** 4 of 10 runs reset the board against 10 of 10 clean on USB; the trace is a garbage `vdev->queue->lock` dereference via `mutex_lock_interruptible` ← `__video_do_ioctl`, identical five times, and it fires with `isp-daemon` stopped too. Do not describe it as unexplained, and do not burn a session re-deriving it — full evidence in `README.md`. `colorimetry=bt709` is mandatory on the ISP path; the driver rejects GStreamer's `bt601` guess.
- **The fragility is the ISP, not the v4l2 layer as a whole — do not generalise one to the other.** Looping `systemctl restart isp-daemon`, two pipelines on **`/dev/video9`**, and `v4l2-ctl --all` against an ISP node have each required a power cycle. The *encoder* is the opposite: 18 concurrent 1080p30 sessions on `/dev/video1` ran clean, and 32 contexts opened without complaint. So "one pipeline at a time" applies to ISP nodes (`/dev/video2`, `/dev/video7-9`), not to `/dev/video0-1`. Still check reachability between ISP runs.
- **Decode serialises; encode does not.** One session on `/dev/video0` works; a second, or any encode starting beside it, wedges the decode permanently with nothing in `dmesg`. Tear down with SIGINT — and never `gst-launch -e` on a stalled decode, because `-e` waits for an EOS that never comes. Measurements: `docs/parallel-encoding-research.md`.
- **`output-io-mode=dmabuf` (enum 4) falls back to mmap silently**, so a dmabuf pipeline can exit 0 while proving nothing. `dmabuf-import` (enum 5) genuinely imports; confirm with `GST_DEBUG=v4l2allocator:5` and read the `allocated N <mode> buffers` lines. The documented dmabuf hang is the MIPI path specifically.
- **`sudo` on the laptop is per-TTY.** Each Bash tool call authenticates separately; run multi-step root work inside a single invocation. `zenity` works as a `SUDO_ASKPASS` helper when there is no TTY.

## Changing the kernel or network config

The board is reachable **only over WiFi**. A failed boot or a broken network config means physical HDMI + keyboard recovery.

- Kernel swaps: use `grub-reboot` for a one-shot boot so failure reverts on the next power cycle, and have HDMI attached.
- Dropping an interface to test: arm a `systemd-run --on-active=<n>` restore first.
- sshd edits: `sshd -t` before restarting, every time.

## Scripts

`scripts/*.sh` run on the **laptop** against a USB-attached SSD, never on the board. They are shellcheck-clean — keep them that way. `make-headless.sh` writes into a mounted rootfs with no chroot, because there is no `qemu-user-static` for arm64 on the laptop.
