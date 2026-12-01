#!/usr/bin/env bash
# Select which NPU kernel driver the board boots, and reboot into it.
#
# Runs ON THE BOARD. Needs passwordless sudo.
#
# NEVER `rmmod aipu` on this board. It panics the kernel: measured 2026-12-01,
# three attempts gave three all-CPU NMI backtraces ending in
# "[rmmod]SMP: stopping secondary CPUs" and three auto-reboots. A driver swap
# therefore goes through a reboot, which is the whole reason this script exists.
#
# Two drivers compete at every boot, and the winner decides which userspace
# stack works at all:
#
#   stock 5.11.0     vendor libnoe / NOE_Engine, i.e. .cix graphs
#                    insmod'd by /usr/bin/load-gpu-modules.sh line 12
#   6.2.0-1+zv3.1    tinygrad ZHOUYI backend, i.e. LLMs
#                    modprobe'd by udev out of the DKMS tree
#
# They cannot coexist. libnoe 2.0.4 is built against the 5.11 UAPI, where
# `aipu_cap.asid_base` is [32] and not [4]; the struct size is encoded in the
# ioctl number, so its first QUERY_CAP against a 6.x driver fails and
# noe_init_context dies.
#
# udev normally wins the race, so the board comes up on zv3 and the vendor
# script's insmod fails harmlessly with "File exists". Blocking udev's modprobe
# hands the boot to the vendor script instead. That block is the only lever
# here, and `insmod` ignores modprobe.d, which is why it still works.
set -euo pipefail

HOLD=/etc/modprobe.d/zz-aipu-hold.conf
REBOOT_DELAY=3

usage() {
    cat <<'EOF'
usage: npu-driver.sh <stock|zv3|status> [--no-reboot]

  stock   boot the vendor 5.11.0 driver (libnoe, .cix graphs)
  zv3     boot the 6.2.0-1+zv3.1 driver (tinygrad ZHOUYI, LLMs)
  status  report what is loaded and which driver the next boot would pick

  --no-reboot   stage the change only; it takes effect on the next boot
EOF
}

loaded_version() {
    if ! lsmod | grep -q '^aipu '; then
        echo "not loaded"
        return
    fi
    # The module exports no version attribute, so read it from the probe banner.
    sudo -n journalctl -k -b 0 2>/dev/null \
        | sed -n 's/.*AIPU KMD (v\([^)]*\)) probe start.*/\1/p' \
        | tail -1 \
        | grep . || echo "loaded, version not in this boot's log"
}

status() {
    echo "loaded:    $(loaded_version)"
    if [ -e "$HOLD" ]; then
        echo "next boot: stock 5.11.0 — udev modprobe held off by $HOLD"
    else
        echo "next boot: zv3 — udev modprobe unblocked, wins the race"
    fi
    ls -l /dev/aipu 2>&1 || true
}

reboot_now() {
    # Detached, so an ssh caller gets its exit status instead of a dropped channel.
    echo "rebooting in ${REBOOT_DELAY}s to load the ${1} driver"
    sudo -n systemd-run --on-active="$REBOOT_DELAY" \
        --unit=npu-driver-reboot /sbin/reboot >/dev/null
}

want=${1:-}
shift || true
no_reboot=0
for arg in "$@"; do
    case "$arg" in
        --no-reboot) no_reboot=1 ;;
        *) usage >&2; exit 2 ;;
    esac
done

case "$want" in
    stock)
        printf 'install aipu /bin/true\n' | sudo -n tee "$HOLD" >/dev/null
        ;;
    zv3)
        sudo -n rm -f "$HOLD"
        ;;
    status)
        status
        exit 0
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac

status
[ "$no_reboot" = 1 ] && { echo "staged only; reboot to apply"; exit 0; }
reboot_now "$want"
