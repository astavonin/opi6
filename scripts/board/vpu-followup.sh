#!/bin/bash
# Follow-up measurements for the X2 VPU fact contract -- the four rows the spec's
# Open items table names, each in its own phase so each gets its own log.
#
# Runs ON THE BOARD. Companion to vpu-evidence.sh, not a replacement: the helper
# block below is copied from it VERBATIM so a cell measured here is comparable to
# the same cell there, and a diff of the two files shows that directly.
#
#   pin    -- governor pinned to `performance`, then the E9 sweep and the E11
#             soak re-run. Brackets the pinned block with an unpinned control at
#             the same session counts, so the comparison is within one run rather
#             than against a different day's log.
#   soak    -- the soak alone, unpinned then pinned, back to back. Exists because
#             the excursion question needs both arms on one board and `pin` only
#             carries the pinned one.
#   rate   -- whether --rate_control/--target_bitrate reach the bitstream, and
#             whether throughput moves when they do.
#   tmpfs  -- E8b and E10's 300-frame block with $WORK on tmpfs, which removes
#             the 933 MB-per-session NVMe write from the decode legs.
#   paced  -- N sessions fed at a real 30 fps, counting per-frame deadline misses
#             rather than aggregate throughput. Needs vpu-paced.py beside this.
#   incident -- re-runs the 2026-11-11 "decode serialises" measurement with its
#             original GStreamer pipelines, beside the reference-client path at
#             the same counts. One phase, one board, so the disagreement between
#             the two stacks is a measurement rather than two dated anecdotes.
#
# SIDE EFFECTS, declared because they change facts the spec records:
#   - sets kernel.panic=10 for the duration and restores the prior value on exit
#   - `pin` writes /sys/class/devfreq/CIXH3010:00/governor and restores it on exit,
#     including on SIGINT -- a board left pinned is a silently wrong later run
#   - writes several GB under $WORK and removes it on exit
#   - does NOT run `dmesg -C`: no phase here needs a clean ring buffer, and
#     clearing it destroys evidence for anything else running on this board
#   - opens no ISP node: every recorded hard hang on this board is on that path
set -u
D=/usr/share/cix/bin/mvx_decoder
E=/usr/share/cix/bin/mvx_encoder
SRC_MP4=/opt/video_h265.mp4
PHASE=${1:-}
case "$PHASE" in
  pin|soak|rate|tmpfs|paced|incident) ;;
  *) printf 'usage: %s pin|soak|rate|tmpfs|paced|incident\n' "$0" >&2; exit 2;;
esac
# tmpfs is the point of that phase, so $WORK moves rather than being overridden
# at the call site, where a forgotten export would silently measure the NVMe.
if [ "$PHASE" = tmpfs ]; then WORK=${WORK:-/dev/shm/vpu-followup.$$}
else WORK=${WORK:-/tmp/vpu-followup.$$}; fi
SOAK_SECONDS=${SOAK_SECONDS:-180}
SOAK_N=${SOAK_N:-18}
ENC_REPS=${ENC_REPS:-3}
DF=/sys/class/devfreq/CIXH3010:00
# PIN_GOV=1 pins the clock for the whole phase. `pin` and `soak` manage the
# governor themselves and ignore it; it exists for `paced`, where the first run
# showed the demand model parking the clock at 300-800 MHz under real-time
# arrival, so "the engine cannot hold N paced streams" and "the governor will
# not clock up for paced arrival" are two different findings that need
# separating.
PIN_GOV=${PIN_GOV:-0}

PANIC_WAS=$(sysctl -n kernel.panic)
GOV_WAS=$(cat "$DF/governor")
cleanup() {
  # The governor restore is first and unconditional: of the three things this
  # trap undoes, it is the only one whose absence corrupts a LATER measurement
  # rather than this one.
  printf '%s' "$GOV_WAS" | sudo -n tee "$DF/governor" >/dev/null 2>&1
  sudo -n sysctl -w "kernel.panic=$PANIC_WAS" >/dev/null 2>&1
  rm -rf "$WORK"
}
trap cleanup EXIT INT TERM
mkdir -p "$WORK" || exit 1
sudo -n sysctl -w kernel.panic=10 >/dev/null

sec() { printf '\n===== %s =====\n' "$1"; }

# --- helper block, copied verbatim from vpu-evidence.sh ----------------------
digest_match() {
  local glob=$1 ref=$2 n=0 ok=0 f
  case "$ref" in
    ''|INVALID) printf 'REF-INVALID'; return;;
  esac
  for f in $glob; do
    [ -e "$f" ] || continue
    n=$((n+1))
    [ "$(md5sum "$f" | cut -d' ' -f1)" = "$ref" ] && ok=$((ok+1))
  done
  printf '%s/%s' "$ok" "$n"
}
validate_ref() {
  local path=$1 want=$2 label=$3 got
  if [ ! -s "$path" ]; then
    printf 'INVALID'; printf '  [%s: file absent or empty]\n' "$label" >&2; return
  fi
  got=$(stat -c%s "$path")
  if [ "$want" != "any" ] && [ "$got" != "$want" ]; then
    printf 'INVALID'; printf '  [%s: %s bytes, expected %s]\n' "$label" "$got" "$want" >&2; return
  fi
  md5sum "$path" | cut -d' ' -f1
}
validate_ref_frames() {
  local path=$1 want=$2 label=$3 got
  if [ ! -s "$path" ]; then
    printf 'INVALID'; printf '  [%s: file absent or empty]\n' "$label" >&2; return
  fi
  got=$(ffprobe -v error -f h264 -select_streams v:0 -count_frames \
          -show_entries stream=nb_read_frames -of csv=p=0 "$path" 2>/dev/null)
  if [ "$got" != "$want" ]; then
    printf 'INVALID'; printf '  [%s: %s frames, expected %s]\n' "$label" "${got:-unreadable}" "$want" >&2; return
  fi
  md5sum "$path" | cut -d' ' -f1
}
sched_dump() { sudo -n cat /sys/kernel/debug/amvx_dev0/sched; }
hot() {
  local best=-1 bz=none t z
  for z in /sys/class/thermal/thermal_zone*; do
    t=$(cat "$z/temp" 2>/dev/null) || continue
    [ -n "$t" ] || continue
    [ "$t" -gt "$best" ] && { best=$t; bz=${z##*/}; }
  done
  printf '%s@%s' "$best" "$bz"
}
cpufreq_all() {
  local out= p
  for p in /sys/devices/system/cpu/cpufreq/policy*; do
    [ -e "$p/scaling_cur_freq" ] || continue
    out="$out${p##*/}=$(cat "$p/scaling_cur_freq") "
  done
  printf '%s' "${out% }"
}
VPU_DF=
df_resolve() {
  local d drv
  for d in /sys/class/devfreq/*; do
    [ -e "$d/cur_freq" ] || continue
    drv=$(readlink -f "$d/device/driver" 2>/dev/null); drv=${drv##*/}
    [ -n "$drv" ] || { drv=$(readlink -f "$d/../driver" 2>/dev/null); drv=${drv##*/}; }
    printf '    %s driver=%s governor=%s cur_freq=%s min=%s max=%s\n' \
      "${d##*/}" "${drv:-unknown}" "$(cat "$d/governor" 2>/dev/null || echo -)" \
      "$(cat "$d/cur_freq")" "$(cat "$d/min_freq" 2>/dev/null || echo -)" \
      "$(cat "$d/max_freq" 2>/dev/null || echo -)"
    [ "$drv" = "amvx_dev" ] && VPU_DF=$d
  done
}
vpu_freq() { [ -n "$VPU_DF" ] && cat "$VPU_DF/cur_freq" 2>/dev/null || printf -- -; }
SAMPLER_MAX=${SAMPLER_MAX:-30}
SAMPLER_PID=
vpu_trans() {
  [ -n "$VPU_DF" ] || return
  sed 's/^\*/ /' "$VPU_DF/trans_stat" | tr -s ' ' | grep -E '^ *[0-9]+:'
}
trans_delta() {
  [ -s "$WORK/t.before" ] && [ -s "$WORK/t.after" ] || { printf 'no-trans'; return; }
  join -j1 -o 1.1,1.2,2.2 \
    <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/t.before" | sort -k1,1) \
    <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/t.after"  | sort -k1,1) 2>/dev/null \
  | awk '$3-$2 > 0 {printf "%sHz:+%sms ", $1, $3-$2}' | sed 's/ $//'
  :
}
sampler_start() {
  : >"$WORK/env.samples"
  ( for i in $(seq "$SAMPLER_MAX"); do
      printf 't=%s %s %s %s\n' "$i" "$(hot)" "$(vpu_freq)" "$(cpufreq_all)" \
        >>"$WORK/env.samples" 2>/dev/null || exit 0
      sleep 1
    done ) & SAMPLER_PID=$!
}
sampler_stop_report() {
  if [ -n "$SAMPLER_PID" ]; then
    pkill -P "$SAMPLER_PID" 2>/dev/null
    kill "$SAMPLER_PID" 2>/dev/null
    wait "$SAMPLER_PID" 2>/dev/null
  fi
  SAMPLER_PID=
  local n hot_max vpu_min vpu_max cpu_max
  if [ ! -s "$WORK/env.samples" ]; then printf 'NO-SAMPLES'; return; fi
  n=$(wc -l <"$WORK/env.samples")
  hot_max=$(awk '{split($2,a,"@"); if (a[1]+0>m){m=a[1]+0; z=a[2]}} END{printf "%s@%s", m, z}' "$WORK/env.samples")
  vpu_min=$(awk '{if ($3!="-" && ($3+0<m || m==0)) m=$3+0} END{print m+0}' "$WORK/env.samples")
  vpu_max=$(awk '{if ($3!="-" && $3+0>m) m=$3+0} END{print m+0}' "$WORK/env.samples")
  cpu_max=$(awk '{for(i=4;i<=NF;i++){split($i,b,"="); if (b[2]+0>m) m=b[2]+0}} END{print m+0}' "$WORK/env.samples")
  printf 'n=%s hot_max=%s vpu_hz=%s..%s cpu_khz_max=%s | series: %s' \
    "$n" "$hot_max" "$vpu_min" "$vpu_max" "$cpu_max" \
    "$(awk '{printf "%s@%s ", $3, $2}' "$WORK/env.samples" | sed 's/ $//')"
}
vpu_clients() {
  command -v ps >/dev/null 2>&1 || { printf 'TOOL-MISSING(ps)'; return; }
  ps -eo comm | grep -cE '^(mvx_encoder|mvx_decoder|gst-launch)'
}
node_holders() {
  local h; h=$(sudo -n fuser /dev/video0 /dev/video1 2>&1 | tr -s ' \n' ' ')
  h=${h# }; h=${h% }
  printf '%s' "${h:-none}"
}
# --- end of the copied block -------------------------------------------------

# --- residency, re-derived because the copied parser breaks on a long uptime --
# `trans_delta` above reads each row's time with `$NF` after `tr -s ' '`. The
# vendor's trans_stat is fixed-width and its header already shows two frequency
# columns run together ("8000000001200000000"), so once a row's time(ms) reaches
# ten digits -- about 11.5 days of uptime -- the last transition COUNT and the
# time merge into one field and `$NF` returns the pair. Measured here on
# 2026-12-14 at 12 days uptime: every 150 MHz delta read `+1000000NNNNms`, which
# is a count increment of 1 times 1e10 plus the real 56-1140 ms. The four
# evidence runs are NOT affected -- run 4's uptime was 2 h 21 m, so its time
# column was seven digits and no merge was possible -- but any re-run on a
# long-lived board is, silently, and the figure still looks like a number.
#
# The fix is to stop taking a delta at all: devfreq resets every counter on any
# write to trans_stat, so a cell can start from zero and read its own residency
# directly. Counts and times are then both small and the columns cannot merge.
# `accounted` is printed as the check: it must come out near the cell's wall
# time, and a merged column makes it absurd instead of plausible.
#
# SIDE EFFECT: this destroys the counters for anything else watching them.
vpu_trans_reset() {
  [ -n "$VPU_DF" ] || return
  printf '0' | sudo -n tee "$VPU_DF/trans_stat" >/dev/null 2>&1
}
vpu_resid() {
  [ -n "$VPU_DF" ] || { printf 'no-trans'; return; }
  sed 's/^\*/ /' "$VPU_DF/trans_stat" | tr -s ' ' | grep -E '^ *[0-9]+:' \
  | awk '{gsub(/:/,"",$1); if ($NF+0>0) printf "%sHz:%sms ", $1, $NF; t+=$NF}
         END{printf "accounted=%sms", t}'
}

# Governor writes, with the write CONFIRMED by a read-back. A phase that assumes
# the pin took is the one way this whole exercise reports a wrong answer while
# looking clean, so every switch prints what sysfs says afterwards.
gov_set() {
  local want=$1 got
  printf '%s' "$want" | sudo -n tee "$DF/governor" >/dev/null 2>&1
  sleep 1
  got=$(cat "$DF/governor")
  printf 'governor requested=%s read_back=%s cur_freq=%s  %s\n' \
    "$want" "$got" "$(cat "$DF/cur_freq")" \
    "$( [ "$got" = "$want" ] && echo OK || echo '!!! PIN DID NOT TAKE -- every row below is suspect')"
}

sec "F1 ENVIRONMENT"
printf 'phase: %s  PIN_GOV=%s\n' "$PHASE" "$PIN_GOV"
printf 'board_clock: %s\n' "$(date -Is)"
printf 'kernel: %s\n' "$(uname -r)"
printf 'uptime: %s\n' "$(uptime -p)"
printf 'loadavg: %s\n' "$(cut -d' ' -f1-3 /proc/loadavg)"
printf 'work_dir: %s  filesystem: %s\n' "$WORK" "$(df -h --output=source,fstype,avail "$WORK" | tail -1 | tr -s ' ')"
printf 'vpu_clients_before_start: %s\n' "$(vpu_clients)"
printf 'holders on /dev/video0 and /dev/video1 before start: %s\n' "$(node_holders)"
printf 'kernel.panic (set by this harness, was %s): %s\n' "$PANIC_WAS" "$(sysctl -n kernel.panic)"
printf 'aipu refcount at start: %s\n' "$(awk '/^aipu/ {print $3}' /proc/modules | head -1)"
printf 'governor at start (restored on exit): %s\n' "$GOV_WAS"
printf 'disable_dfs: %s  (N means the driver DFS is enabled)\n' "$(sudo -n cat /sys/module/amvx/parameters/disable_dfs)"
printf 'polling_interval: %s  available_frequencies: %s\n' \
  "$(cat "$DF/polling_interval")" "$(cat "$DF/available_frequencies")"
printf 'available_governors: %s\n' "$(cat "$DF/available_governors")"
printf -- '--- every devfreq domain:\n'; df_resolve
printf 'resolved VPU devfreq domain: %s\n' "${VPU_DF:-NOT RESOLVED}"

sec "F2 FIXTURES AND REFERENCES, same construction as E5"
printf 'source: %s  %s bytes  ffprobe(w,h,frames,rate)=%s\n' "$SRC_MP4" "$(stat -c%s "$SRC_MP4")" \
  "$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=width,height,nb_read_frames,r_frame_rate -of csv=p=0 "$SRC_MP4")"
ffmpeg -y -loglevel error -i "$SRC_MP4" -c:v copy -bsf:v hevc_mp4toannexb -frames:v 60  -f hevc "$WORK/s60.265"
ffmpeg -y -loglevel error -i "$SRC_MP4" -c:v copy -bsf:v hevc_mp4toannexb -frames:v 300 -f hevc "$WORK/s300.265"
sync
for f in s60.265 s300.265; do
  printf '%s: %s bytes  ffprobe(w,h,frames)=%s  md5=%s\n' "$f" "$(stat -c%s "$WORK/$f")" \
    "$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=width,height,nb_read_frames -of csv=p=0 "$WORK/$f")" \
    "$(md5sum "$WORK/$f" | cut -d' ' -f1)"
done
FRAME_BYTES=$((1920*1080*3/2))
printf 'one 1080p NV12/I420 frame = %s bytes\n' "$FRAME_BYTES"
for src in s60 s300; do
  att=0
  for a in 1 2 3; do
    att=$a
    $D -i hevc -f raw --dev /dev/video0 "$WORK/$src.265" "$WORK/${src}.yuv" >/dev/null 2>&1
    [ -s "$WORK/${src}.yuv" ] && break
  done
  printf '%s.yuv: %s bytes = %s frames  md5=%s  (decode attempts needed: %s)\n' \
    "$src" "$(stat -c%s "$WORK/${src}.yuv")" \
    "$(( $(stat -c%s "$WORK/${src}.yuv") / FRAME_BYTES ))" \
    "$(md5sum "$WORK/${src}.yuv" | cut -d' ' -f1)" "$att"
done
DEC60_REF=$(validate_ref  "$WORK/s60.yuv"  $((60*FRAME_BYTES))  'decode 60f ref')
DEC300_REF=$(validate_ref "$WORK/s300.yuv" $((300*FRAME_BYTES)) 'decode 300f ref')
$E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s60.yuv"  "$WORK/encref60.h264"  >/dev/null 2>&1
$E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/encref300.h264" >/dev/null 2>&1
ENC60_REF=$(validate_ref_frames  "$WORK/encref60.h264"   60 'encode 60f ref')
ENC300_REF=$(validate_ref_frames "$WORK/encref300.h264" 300 'encode 300f ref')
printf -- '--- sequential single-session references, validated:\n'
printf '    decode  60f: %s bytes  md5=%s\n' "$(stat -c%s "$WORK/s60.yuv")"  "$DEC60_REF"
printf '    decode 300f: %s bytes  md5=%s\n' "$(stat -c%s "$WORK/s300.yuv")" "$DEC300_REF"
for r in encref60 encref300; do
  printf '    %s: %s bytes  ffprobe_frames=%s  mean_bitrate=%s\n' "$r" "$(stat -c%s "$WORK/$r.h264")" \
    "$(ffprobe -v error -f h264 -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$WORK/$r.h264" 2>/dev/null)" \
    "$(awk -v b="$(stat -c%s "$WORK/$r.h264")" -v f="${r#encref}" 'BEGIN{printf "%.2f Mbps", b*8/(f/30)/1e6}')"
done
printf '    encode  60f md5=%s\n' "$ENC60_REF"
printf '    encode 300f md5=%s\n' "$ENC300_REF"
for r in "$DEC60_REF" "$DEC300_REF" "$ENC60_REF" "$ENC300_REF"; do
  [ "$r" = INVALID ] && printf '!!! a reference is INVALID -- every digest_match against it reports REF-INVALID\n'
done

# One encode sweep cell, measured exactly as E9 measures it. Factored out only
# because `pin` runs the same cell under two governors and must not run two
# slightly different versions of it.
enc_cell() {
  local N=$1 r=$2 tag=$3 W_ S
  rm -f "$WORK"/e*.h264
  # Reset, then snapshot: `t.before` is all zeros, so trans_delta and vpu_resid
  # below read the SAME window through the two parsers and any merge artifact
  # shows up as a disagreement on one line rather than as a number to trust.
  vpu_trans_reset
  vpu_trans >"$WORK/t.before"
  S=$(date +%s.%N)
  for i in $(seq "$N"); do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/e$i.h264" >/dev/null 2>&1 ) & done
  wait
  W_=$(echo "$(date +%s.%N) - $S" | bc)
  vpu_trans >"$WORK/t.after"
  printf '%-10s %-2s %-4s %-13s %-7s %-14s %-8s %-46s %s\n' "$tag" "$N" "$r" \
    "$(digest_match "$WORK/e*.h264" "$ENC300_REF")" \
    "$(printf '%.3f' "$W_")" "$(echo "scale=1; $N*300/$W_" | bc)" \
    "$(echo "scale=2; $N*300/$W_/30" | bc)" "$(vpu_resid)" "$(trans_delta)"
  rm -f "$WORK"/e*.h264
}

# One soak block. Factored out because `soak` runs it under both governors and
# the whole point is that the two are the same code.
soak_block() {
  local tag=$1 END it W S ENVR TRANSD RESID
  printf 'governor: %s  disable_dfs: %s\n' "$(cat "$DF/governor")" \
    "$(sudo -n cat /sys/module/amvx/parameters/disable_dfs)"
  printf 'tag    iter  wall_s  aggregate_fps  streams  digest_match  residency / env_during_burst\n'
  END=$(( $(date +%s) + SOAK_SECONDS )); it=0
  while [ "$(date +%s)" -lt "$END" ]; do
    it=$((it+1)); rm -f "$WORK"/k*.h264
    vpu_trans_reset
    vpu_trans >"$WORK/trans.before"
    S=$(date +%s.%N)
    kpids=()
    for i in $(seq "$SOAK_N"); do
      ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/k$i.h264" >/dev/null 2>&1 ) &
      kpids+=("$!")
    done
    sampler_start
    wait "${kpids[@]}"
    vpu_trans >"$WORK/trans.after"
    W=$(echo "$(date +%s.%N) - $S" | bc)
    ENVR=$(sampler_stop_report)
    RESID=$(vpu_resid)
    TRANSD=$(join -j1 -o 1.1,1.2,2.2 \
               <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/trans.before" | sort -k1,1) \
               <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/trans.after"  | sort -k1,1) 2>/dev/null \
             | awk '$3-$2 > 0 {printf "%sHz:+%sms ", $1, $3-$2}')
    printf '%-6s %-5s %-7s %-14s %-8s %-13s %s\n' "$tag" "$it" "$(printf '%.3f' "$W")" \
      "$(echo "scale=1; $SOAK_N*300/$W" | bc)" "$(echo "scale=2; $SOAK_N*300/$W/30" | bc)" \
      "$(digest_match "$WORK/k*.h264" "$ENC300_REF")" \
      "resid: $RESID | old_parser: ${TRANSD:-none} | $ENVR"
  done
  rm -f "$WORK"/k*.h264
  printf 'measured window total: see wall_s column; loop budget was %ss\n' "$SOAK_SECONDS"
}

case "$PHASE" in

# ---------------------------------------------------------------- pin --------
pin)
sec "F3 UNPINNED CONTROL, before the pin -- E9 cells at N=1,2,4"
printf 'Measured in THIS run, under the governor the four evidence runs used, so\n'
printf 'the pinned block below is compared against the same board state rather\n'
printf 'than against a different day. governor=%s\n' "$(cat "$DF/governor")"
printf 'governor   N  rep  digest_match  wall_s  aggregate_fps  streams  residency_delta\n'
for N in 1 2 4; do for r in $(seq "$ENC_REPS"); do enc_cell "$N" "$r" ondemand; done; done

sec "F4 PIN THE CLOCK"
gov_set performance
printf 'trans_stat after the pin, verbatim (current OPP carries the star):\n'
sed 's/^/    /' "$DF/trans_stat"

sec "F5 ENCODE SWEEP at 300-frame sessions, clock PINNED, ${ENC_REPS} repetitions per N"
printf 'reference: %s   Same cells as E9, same reference, same reps.\n' "$ENC300_REF"
printf 'C29 predicts N=1 near 530-560 fps rather than the 347 the sweeps measured.\n'
printf 'governor   N  rep  digest_match  wall_s  aggregate_fps  streams  residency_delta\n'
for N in 1 2 4 6 8 12 16 20 24; do
  for r in $(seq "$ENC_REPS"); do enc_cell "$N" "$r" performance; done
done

sec "F6 SOAK, ${SOAK_N} encode sessions for ${SOAK_SECONDS}s, clock PINNED"
printf 'Same construction as E11. The question is whether the ~1-second 150 MHz\n'
printf 'excursion that appears in roughly one iteration in six survives the pin.\n'
printf 'If it does, something below the governor is moving the clock.\n'
soak_block pinned

sec "F7 UNPIN, then the SAME control again"
gov_set "$GOV_WAS"
printf 'The control is repeated after the pinned block as well as before it, so a\n'
printf 'difference cannot be read off a board that merely got hotter meanwhile.\n'
printf 'governor   N  rep  digest_match  wall_s  aggregate_fps  streams  residency_delta\n'
for N in 1 2 4; do for r in $(seq "$ENC_REPS"); do enc_cell "$N" "$r" ondemand2; done; done
printf 'hottest zone at close: %s\n' "$(hot)"
;;

# --------------------------------------------------------------- soak -------
soak)
sec "F3 SOAK UNPINNED, the control -- ${SOAK_N} sessions for ${SOAK_SECONDS}s"
printf 'Both soaks in this phase run back to back on one board, and both read\n'
printf 'residency from reset counters rather than from a delta, so neither carries\n'
printf 'the long-uptime parse defect the helper comment above records. The question\n'
printf 'is the 150 MHz excursion: present here, and present or absent under the pin.\n'
gov_set "$GOV_WAS"
soak_block unpinned

sec "F4 SOAK PINNED"
gov_set performance
soak_block pinned

sec "F5 UNPIN"
gov_set "$GOV_WAS"
printf 'hottest zone at close: %s\n' "$(hot)"
;;

# --------------------------------------------------------------- rate --------
rate)
sec "F3 WHAT THE DRIVER ADVERTISES"
printf -- '--- bitrate-related controls on the encode node, verbatim:\n'
v4l2-ctl -d /dev/video1 --list-ctrls 2>&1 | grep -E 'bitrate|frame_level|qp_value|gop_size' | sed 's/^/    /'
printf -- '--- what the reference client sends, from its own log at the default:\n'
$E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s60.yuv" "$WORK/probe.h264" 2>&1 \
  | grep -iE 'rateControl|bitrate' | head -5 | sed 's/^/    /'
rm -f "$WORK/probe.h264"

sec "F4 DOES A BITRATE SETTING REACH THE BITSTREAM, N=1, 300 frames"
printf 'Each arm encodes the SAME 300-frame reference input, so output size is the\n'
printf 'only thing that varies. mean_Mbps is bytes*8/(frames/30) for every arm --\n'
printf 'one convention throughout, even where the encoder declares a different fps.\n'
printf 'The client log line is captured per arm: a target that never reaches the\n'
printf 'driver and a target the driver ignores are different findings.\n'
printf '%-40s %-4s %-11s %-7s %-12s %-11s %-8s %s\n' \
  arm rc out_bytes frames mean_Mbps_at30 bytes/frame wall_s setRateControl
rate_cell() {
  local label=$1; shift
  local out="$WORK/rc.h264" S W_ b f
  rm -f "$out"
  S=$(date +%s.%N)
  timeout 180 $E "$@" -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 \
    "$WORK/s300.yuv" "$out" >"$WORK/rc.log" 2>&1; local rc=$?
  W_=$(echo "$(date +%s.%N) - $S" | bc)
  b=$(stat -c%s "$out" 2>/dev/null || echo 0)
  f=$(ffprobe -v error -f h264 -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$out" 2>/dev/null)
  printf '%-40s %-4s %-11s %-7s %-12s %-11s %-8s %s\n' "$label" "$rc" "$b" "${f:-unreadable}" \
    "$(awk -v b="$b" -v f="${f:-0}" 'BEGIN{if(f>0) printf "%.2f", b*8/(f/30)/1e6; else print "-"}')" \
    "$(awk -v b="$b" -v f="${f:-0}" 'BEGIN{if(f>0) printf "%d", b/f; else print "-"}')" \
    "$(printf '%.3f' "$W_")" \
    "$(grep -m1 -oE 'setRateControl\(.*\)' "$WORK/rc.log" | tr -d ' ' || echo none)"
  rm -f "$out"
}
rate_cell 'default: rate_control off, fps 24'
rate_cell 'fps 30, rate control still off'          -v 30
for bps in 1000000 2000000 4000000 8000000 16000000; do
  rate_cell "constant ${bps} fps30"                 -v 30 --rate_control constant --target_bitrate "$bps"
done
rate_cell 'variable 4000000 fps30'                  -v 30 --rate_control variable --target_bitrate 4000000 --max_bitrate 8000000
rate_cell 'cvbr 4000000 fps30'                      -v 30 --rate_control cvbr     --target_bitrate 4000000 --max_bitrate 8000000
rate_cell 'standard 4000000 fps30'                  -v 30 --rate_control standard --target_bitrate 4000000
# The advertised default, requested explicitly. If 500 kbps is reachable, the
# spec's "advertised but not applied" line is about the client, not the driver.
rate_cell 'constant 500000 fps30 (the advertised default)' -v 30 --rate_control constant --target_bitrate 500000

sec "F5 DOES THROUGHPUT MOVE WHEN RATE CONTROL IS ON"
printf 'The capacity figures in the evidence base were all measured at rate control\n'
printf 'off. These cells hold everything else constant and switch it on, at one\n'
printf 'session and at two counts from the flat part of the curve.\n'
printf 'reference for the OFF arm: %s   the ON arms produce a different bitstream,\n' "$ENC300_REF"
printf 'so their digest is reported against the FIRST session of their own cell\n'
printf 'instead -- a self-consistency check, not a match against E9.\n'
printf '%-28s %-2s %-4s %-12s %-7s %-14s %-8s %s\n' \
  arm N rep self_consistent wall_s aggregate_fps streams residency_delta
rate_sweep_cell() {
  local label=$1 N=$2 r=$3; shift 3
  local S W_ first ok=0 n=0 f
  rm -f "$WORK"/e*.h264
  vpu_trans >"$WORK/t.before"
  S=$(date +%s.%N)
  for i in $(seq "$N"); do
    ( $E "$@" -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/e$i.h264" >/dev/null 2>&1 ) &
  done
  wait
  W_=$(echo "$(date +%s.%N) - $S" | bc)
  vpu_trans >"$WORK/t.after"
  first=$(md5sum "$WORK/e1.h264" 2>/dev/null | cut -d' ' -f1)
  for f in "$WORK"/e*.h264; do
    [ -e "$f" ] || continue; n=$((n+1))
    [ "$(md5sum "$f" | cut -d' ' -f1)" = "$first" ] && ok=$((ok+1))
  done
  printf '%-28s %-2s %-4s %-12s %-7s %-14s %-8s %s\n' "$label" "$N" "$r" "$ok/$n" \
    "$(printf '%.3f' "$W_")" "$(echo "scale=1; $N*300/$W_" | bc)" \
    "$(echo "scale=2; $N*300/$W_/30" | bc)" "$(trans_delta)"
  rm -f "$WORK"/e*.h264
}
for N in 1 8 16; do
  for r in $(seq "$ENC_REPS"); do rate_sweep_cell 'rc off (baseline)' "$N" "$r" -v 30; done
  for r in $(seq "$ENC_REPS"); do rate_sweep_cell 'rc constant 4Mbps' "$N" "$r" -v 30 --rate_control constant --target_bitrate 4000000; done
  for r in $(seq "$ENC_REPS"); do rate_sweep_cell 'rc constant 1Mbps' "$N" "$r" -v 30 --rate_control constant --target_bitrate 1000000; done
done
printf 'hottest zone at close: %s\n' "$(hot)"
;;

# -------------------------------------------------------------- tmpfs --------
tmpfs)
sec "F3 DECODE RATE at 300-frame sessions, OUTPUT TO TMPFS -- E8b re-run"
printf 'Same cells as E8b, same reference construction, $WORK on %s.\n' "$(df --output=fstype "$WORK" | tail -1)"
printf 'The only change is where the 933 MB per session is written.\n'
printf 'reference: %s\n' "$DEC300_REF"
printf 'N  rep  digest_match  wall_s  aggregate_fps  bytes_written  shm_avail_after\n'
for N in 1 2 4; do
  for r in $(seq "$ENC_REPS"); do
    rm -f "$WORK"/D*.yuv
    S=$(date +%s.%N)
    for i in $(seq "$N"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s300.265" "$WORK/D$i.yuv" >/dev/null 2>&1 ) & done
    wait
    W=$(echo "$(date +%s.%N) - $S" | bc)
    printf '%-2s %-4s %-13s %-7s %-14s %-14s %s\n' "$N" "$r" "$(digest_match "$WORK/D*.yuv" "$DEC300_REF")" \
      "$(printf '%.3f' "$W")" "$(echo "scale=1; $N*300/$W" | bc)" "$((N*300*FRAME_BYTES))" \
      "$(df -h --output=avail "$WORK" | tail -1 | tr -d ' ')"
  done
done
rm -f "$WORK"/D*.yuv

sec "F4 SHARED BUDGET at 300 frames per leg, OUTPUT TO TMPFS -- E10's second block re-run"
printf 'Capped at 4 per leg exactly as E10 is, so the two tables are comparable\n'
printf 'cell for cell. E10 capped it because of the NVMe write; this phase removes\n'
printf 'that reason but keeps the cap, because changing two things measures neither.\n'
printf 'per_leg  mix            rep  wall_s  dec_digest  enc_digest  bytes_written\n'
for L in 4; do
  for mix in "$L 0" "$L $L" "0 $L"; do
    set -- $mix; ND=$1; NE=$2
    for r in $(seq "$ENC_REPS"); do
      rm -f "$WORK"/BD*.yuv "$WORK"/BE*.h264
      S=$(date +%s.%N)
      [ "$ND" -gt 0 ] && for i in $(seq "$ND"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s300.265" "$WORK/BD$i.yuv" >/dev/null 2>&1 ) & done
      [ "$NE" -gt 0 ] && for i in $(seq "$NE"); do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/BE$i.h264" >/dev/null 2>&1 ) & done
      wait
      W=$(echo "$(date +%s.%N) - $S" | bc)
      printf '%-8s %-14s %-4s %-7s %-11s %-11s %s\n' "$L" "${ND}dec+${NE}enc" "$r" "$(printf '%.3f' "$W")" \
        "$( [ "$ND" -gt 0 ] && digest_match "$WORK/BD*.yuv" "$DEC300_REF" || echo - )" \
        "$( [ "$NE" -gt 0 ] && digest_match "$WORK/BE*.h264" "$ENC300_REF" || echo - )" \
        "$((ND*300*FRAME_BYTES))"
    done
  done
done
rm -f "$WORK"/BD*.yuv "$WORK"/BE*.h264
printf 'hottest zone at close: %s\n' "$(hot)"
;;

# ----------------------------------------------------------- incident -------
# Re-runs the 2026-11-11 measurement that produced the "decode serialises"
# claim, with its original pipelines, beside the reference-client path at the
# same session counts. The two disagree, and that disagreement is the finding --
# so both arms have to run on one board within one phase, or the comparison is
# again two facts about two days.
incident)
sec "F3 THE ORIGINAL PIPELINES, verbatim from vpu-parallel.sh at 759a3c8 (2026-11-11)"
GDEC="filesrc location=$SRC_MP4 ! qtdemux ! h265parse ! v4l2h265dec ! fakesink sync=false"
GENC="videotestsrc num-buffers=300 pattern=smpte is-live=false ! video/x-raw,format=NV12,width=1920,height=1080,framerate=30/1,colorimetry=bt709 ! v4l2h264enc output-io-mode=mmap ! h264parse"
printf 'decode: gst-launch-1.0 -q %s\n' "$GDEC"
printf 'encode: gst-launch-1.0 -q %s ! filesink location=...\n' "$GENC"
printf 'Teardown is SIGINT, never SIGKILL, and never `gst-launch -e`: a wedged\n'
printf 'decoder never delivers the EOS that -e waits for, which turns one hang\n'
printf 'into two. That is the original script rule, kept.\n'
printf 'source: %s  %s bytes\n' "$SRC_MP4" "$(stat -c%s "$SRC_MP4")"

sec "F4 GSTREAMER DECODE, 1 2 and 3 concurrent, the claim as it was measured"
printf 'STALLED is rc=124 -- the session was still running when the 25 s cap fired,\n'
printf 'against a sequential decode that takes about a second. redistribute_latency\n'
printf 'is counted because the original note says a stalled session emits two of\n'
printf 'those lines and then stops producing buffers.\n'
printf '%-2s %-4s %-5s %-4s %-8s %-9s %-11s %s\n' \
  N rep sess rc wall_s verdict redist_lat first_error
for N in 1 2 3; do
  for r in 1 2 3; do
    rm -f "$WORK"/gd*.log
    for i in $(seq "$N"); do
      ( S=$(date +%s.%N)
        env -u GST_DEBUG timeout -s INT 25 gst-launch-1.0 $GDEC >"$WORK/gd$i.log" 2>&1
        printf '%s %s\n' "$?" "$(echo "$(date +%s.%N) - $S" | bc)" >"$WORK/gd$i.rc" ) &
    done
    wait
    for i in $(seq "$N"); do
      read -r rc w <"$WORK/gd$i.rc"
      printf '%-2s %-4s %-5s %-4s %-8s %-9s %-11s %s\n' "$N" "$r" "$i" "$rc" \
        "$(printf '%.3f' "$w")" \
        "$( [ "$rc" = 124 ] && echo STALLED || { [ "$rc" = 0 ] && echo completed || echo "rc=$rc"; } )" \
        "$(grep -c 'Redistribute latency' "$WORK/gd$i.log")" \
        "$(grep -m1 -oE 'ERROR.{0,70}' "$WORK/gd$i.log" | head -1 || echo none)"
    done
  done
done

sec "F5 THE SAME COUNTS THROUGH THE REFERENCE CLIENT, same board, same phase"
printf 'reference: %s   Identical session counts, identical source clip, taken\n' "$DEC300_REF"
printf 'through mvx_decoder instead of GStreamer. digest_match is against the\n'
printf 'sequential single-session reference, so "it completed" means byte-exact\n'
printf 'and not merely "it exited 0".\n'
printf 'N  rep  digest_match  wall_s  aggregate_fps\n'
for N in 1 2 3; do
  for r in 1 2 3; do
    rm -f "$WORK"/D*.yuv
    S=$(date +%s.%N)
    for i in $(seq "$N"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s300.265" "$WORK/D$i.yuv" >/dev/null 2>&1 ) & done
    wait
    W=$(echo "$(date +%s.%N) - $S" | bc)
    printf '%-2s %-4s %-13s %-7s %s\n' "$N" "$r" "$(digest_match "$WORK/D*.yuv" "$DEC300_REF")" \
      "$(printf '%.3f' "$W")" "$(echo "scale=1; $N*300/$W" | bc)"
  done
done
rm -f "$WORK"/D*.yuv

sec "F6 ENCODE BESIDE DECODE, the 'wedges it permanently' case, both stacks"
printf 'Arm 1 is the original: two GStreamer encodes beside one GStreamer decode.\n'
printf 'Arm 2 gives the decode a 1 s head start, which the original note says does\n'
printf 'not help. Arm 3 is the same shape through the reference client.\n'
printf '%-22s %-5s %-4s %-8s %-9s %s\n' arm sess rc wall_s verdict detail
gst_mix() {
  local label=$1 lead=$2
  rm -f "$WORK"/mx*.log "$WORK"/mx*.rc "$WORK"/mx*.h264
  ( S=$(date +%s.%N)
    env -u GST_DEBUG timeout -s INT 40 gst-launch-1.0 $GDEC >"$WORK/mxdec.log" 2>&1
    printf '%s %s\n' "$?" "$(echo "$(date +%s.%N) - $S" | bc)" >"$WORK/mxdec.rc" ) &
  [ "$lead" -gt 0 ] && sleep "$lead"
  for i in 1 2; do
    ( S=$(date +%s.%N)
      env -u GST_DEBUG timeout -s INT 40 gst-launch-1.0 $GENC ! filesink location="$WORK/mxenc$i.h264" >"$WORK/mxenc$i.log" 2>&1
      printf '%s %s\n' "$?" "$(echo "$(date +%s.%N) - $S" | bc)" >"$WORK/mxenc$i.rc" ) &
  done
  wait
  local rc w
  read -r rc w <"$WORK/mxdec.rc"
  printf '%-22s %-5s %-4s %-8s %-9s %s\n' "$label" dec "$rc" "$(printf '%.3f' "$w")" \
    "$( [ "$rc" = 124 ] && echo STALLED || { [ "$rc" = 0 ] && echo completed || echo "rc=$rc"; } )" \
    "redistribute_latency=$(grep -c 'Redistribute latency' "$WORK/mxdec.log")"
  for i in 1 2; do
    read -r rc w <"$WORK/mxenc$i.rc"
    printf '%-22s %-5s %-4s %-8s %-9s %s\n' "$label" "enc$i" "$rc" "$(printf '%.3f' "$w")" \
      "$( [ "$rc" = 124 ] && echo STALLED || { [ "$rc" = 0 ] && echo completed || echo "rc=$rc"; } )" \
      "out_bytes=$(stat -c%s "$WORK/mxenc$i.h264" 2>/dev/null || echo 0)"
  done
  rm -f "$WORK"/mx*.h264
}
gst_mix 'gst: 2enc+1dec'       0
gst_mix 'gst: dec 1s first'    1
printf -- '--- arm 3, the same shape through the reference client:\n'
printf '%-22s %-5s %-4s %-8s %-9s %s\n' arm sess rc wall_s verdict detail
rm -f "$WORK"/D*.yuv "$WORK"/e*.h264
S=$(date +%s.%N)
( $D -i hevc -f raw --dev /dev/video0 "$WORK/s300.265" "$WORK/D1.yuv" >/dev/null 2>&1; printf 'ok\n' >"$WORK/rdec.rc" ) &
for i in 1 2; do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/e$i.h264" >/dev/null 2>&1 ) & done
wait
W=$(echo "$(date +%s.%N) - $S" | bc)
printf '%-22s %-5s %-4s %-8s %-9s %s\n' 'mvx: 2enc+1dec' all - "$(printf '%.3f' "$W")" \
  'completed' "dec_digest=$(digest_match "$WORK/D1.yuv" "$DEC300_REF") enc_digest=$(digest_match "$WORK/e*.h264" "$ENC300_REF")"
rm -f "$WORK"/D*.yuv "$WORK"/e*.h264

sec "F7 WHAT THE SCHEDULER SAW, and what dmesg did not"
printf 'The original note says a stalled session holds a perfectly normal LSID and\n'
printf 'that dmesg records nothing. Both halves are re-read here at idle, after the\n'
printf 'arms above, so the LSID state is the post-run one.\n'
printf -- '--- sched at idle, verbatim:\n'; sched_dump | sed 's/^/    /'
printf -- '--- MVX lines in dmesg over this phase:\n'
sudo -n dmesg --since '-10min' 2>/dev/null | grep 'MVX' | tail -25 | sed 's/^/    /' || printf '    (none)\n'
printf 'hottest zone at close: %s\n' "$(hot)"
;;

# -------------------------------------------------------------- paced --------
paced)
PACER=$(dirname "$0")/vpu-paced.py
[ -r "$PACER" ] || { printf '!!! %s not found beside this script\n' "$PACER"; exit 1; }
sec "F3 PACED REAL-TIME ENCODE -- deadline misses, not aggregate throughput"
printf 'Every other table in this evidence base is batch throughput: the input is\n'
printf 'already in RAM and the encoder is fed as fast as it will take. This one\n'
printf 'paces each session at a real 30 fps and asks a different question -- does\n'
printf 'a frame come out within its period. The pacing source is a live\n'
printf 'videotestsrc, so this measures the encoder under real-time arrival, NOT a\n'
printf 'camera: no capture path is opened here either.\n'
printf 'Per-frame latency is the encoder sink-pad to src-pad interval for the same\n'
printf 'buffer, read off GStreamer pad probes in %s.\n' "$(basename "$PACER")"
if [ "$PIN_GOV" = 1 ]; then
  printf -- '--- PIN_GOV=1: pinning the clock for this phase\n'
  gov_set performance
fi
printf 'governor: %s\n' "$(cat "$DF/governor")"
printf 'gstreamer: %s\n' "$(gst-inspect-1.0 --version | head -1)"
# One cell: N paced sessions, one summary line per SESSION. Per session and not
# per cell because a cell mean hides the one session that fell behind, and "did
# every session hold rate" is the entire question.
paced_cell() {
  local N=$1 r=$2 tag=$3; shift 3
  local S W_
  vpu_trans >"$WORK/t.before"
  rm -f "$WORK"/paced-*.json
  S=$(date +%s.%N)
  for i in $(seq "$N"); do
    ( python3 "$PACER" --frames 300 --fps 30 --width 1920 --height 1080 \
        --session "$i" --out "$WORK/paced-$i.json" "$@" >/dev/null 2>&1 ) &
  done
  wait
  W_=$(echo "$(date +%s.%N) - $S" | bc)
  vpu_trans >"$WORK/t.after"
  python3 - "$WORK" "$tag" "$N" "$r" "$W_" "$(trans_delta)" <<'PY'
import glob, json, os, sys
work, tag, N, r, wall, resid = sys.argv[1:7]
for p in sorted(glob.glob(work + "/paced-*.json"),
                key=lambda q: int(os.path.basename(q).split("-")[1].split(".")[0])):
    try:
        d = json.load(open(p))
    except Exception as e:
        print(f"{tag:<11} {N:<3} {r:<4} {os.path.basename(p):<6} UNREADABLE {e}")
        continue
    ok = "ok" if d["complete"] else "INCOMPLETE"
    print(f"{tag:<11} {N:<3} {r:<4} {d['session']:<5} {d['frames']:<7} "
          f"{float(wall):<8.3f} {d['expected_s']:<7.2f} {d['lat_p50_ms']:<8.1f} "
          f"{d['lat_p95_ms']:<8.1f} {d['lat_max_ms']!s:<9} {d['miss_33ms']:<7} "
          f"{d['miss_1000ms']:<7} {d['max_out_gap_ms']!s:<9} {ok:<11} {resid}")
PY
}
printf '%-11s %-3s %-4s %-5s %-7s %-8s %-7s %-8s %-8s %-9s %-7s %-7s %-9s %-11s %s\n' \
  arm N rep sess frames wall_s exp_s lat_p50 lat_p95 lat_max miss33 miss1s max_gap complete residency
for N in 1 4 8 12 16 18 20 24; do
  for r in 1 2; do paced_cell "$N" "$r" encode; done
done

sec "F4 THE SOURCE WITHOUT THE ENCODER -- is the harness the limit at high N"
printf 'Identical pipeline with v4l2h264enc removed. If the paced source alone\n'
printf 'cannot hold 30 fps at these counts then a miss above is this harness, not\n'
printf 'the engine. Run at the three highest counts only, which is where software\n'
printf '1080p synthesis was previously recorded as becoming the bottleneck.\n'
printf '%-11s %-3s %-4s %-5s %-7s %-8s %-7s %-8s %-8s %-9s %-7s %-7s %-9s %-11s %s\n' \
  arm N rep sess frames wall_s exp_s lat_p50 lat_p95 lat_max miss33 miss1s max_gap complete residency
for N in 16 20 24; do
  paced_cell "$N" 1 src-only --no-encoder
done
printf 'hottest zone at close: %s\n' "$(hot)"
;;
esac

sec "F9 CLOSE"
printf 'board_clock: %s\n' "$(date -Is)"
printf 'governor now: %s  (started as %s; the exit trap restores it)\n' "$(cat "$DF/governor")" "$GOV_WAS"
printf 'vpu_clients_at_close: %s\n' "$(vpu_clients)"
printf 'holders on /dev/video0 and /dev/video1 at close: %s\n' "$(node_holders)"
printf 'aipu refcount at close: %s\n' "$(awk '/^aipu/ {print $3}' /proc/modules | head -1)"
printf 'MVX driver lines in dmesg over the last 30 min: %s\n' \
  "$(sudo -n dmesg --since '-30min' 2>/dev/null | grep -c 'MVX')"
sudo -n dmesg --since '-30min' 2>/dev/null | grep 'MVX' | tail -20 | sed 's/^/    /'
printf 'amvx module unload events in this window: %s\n' \
  "$(sudo -n dmesg --since '-30min' 2>/dev/null | grep -c 'amvx.*remov')"
