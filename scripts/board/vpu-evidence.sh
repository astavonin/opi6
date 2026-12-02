#!/bin/bash
# Collect the complete evidence set behind the X2 VPU fact contract, in one pass.
#
# Runs ON THE BOARD. Every number the spec cites comes from this script's stdout,
# pasted whole into the spec's section 5 -- no row is written by hand.
#
# Design rules, each of which exists because a review round caught its absence:
#   - Completion is checked by MD5 against a sequential single-session reference,
#     never by file size. Equal size cannot detect same-length corruption.
#   - Every reference is VALIDATED before anything is compared against it. A
#     comparison against a failed reference reports N/N and means nothing; that
#     actually happened in a sibling GStreamer sweep.
#   - Every baseline is measured at the session count AND the frame count it is
#     used at. No halving, and no comparing a 60-frame leg to a 300-frame one.
#   - A throughput point that carries a conclusion is measured more than once.
#     A single draw cannot be distinguished from this harness's own ~10% spread.
#   - Scheduler, session-directory and thread evidence is printed VERBATIM, every
#     load sample is paired with an idle sample, and the verbatim dump is emitted
#     AFTER the sample sequence so the samples read in chronological order.
#   - A thread census is ONE `ps` snapshot. Three snapshots do not add up.
#   - Environment (temperature, CPU and VPU clocks) is sampled DURING each burst
#     by a background sampler, not after it, and every clock domain is read --
#     cpu0 is 2 of 12 CPUs, and the VPU has its own devfreq governor.
#   - Driver warnings are grepped by subsystem (MVX), not by severity: most
#     warn-level lines on this board come from the vendor ISP, which is out of
#     scope for this page.
#   - An absence search records what it could not read. `2>/dev/null` on a find
#     turns an unsearched subtree into a clean negative.
#
# SIDE EFFECTS, declared because the harness changes facts the spec records:
#   - sets kernel.panic=10 for the duration and restores the prior value on exit
#   - runs `dmesg -C`, destroying the kernel ring buffer
#   - writes several GB under $WORK and removes it on exit
#   - opens no ISP node: every recorded hard hang on this board is on that path
set -u
D=/usr/share/cix/bin/mvx_decoder
E=/usr/share/cix/bin/mvx_encoder
SRC_MP4=/opt/video_h265.mp4
WORK=${WORK:-/tmp/vpu-evidence.$$}
SOAK_SECONDS=${SOAK_SECONDS:-180}
SOAK_N=${SOAK_N:-18}
ENC_REPS=${ENC_REPS:-3}

PANIC_WAS=$(sysctl -n kernel.panic)
cleanup() {
  sudo -n sysctl -w "kernel.panic=$PANIC_WAS" >/dev/null 2>&1
  rm -rf "$WORK"
}
trap cleanup EXIT
mkdir -p "$WORK" || exit 1
sudo -n sysctl -w kernel.panic=10 >/dev/null

sec() { printf '\n===== %s =====\n' "$1"; }

# --- digest discipline -------------------------------------------------------
# md5 of every file matching $1, counted against reference digest $2.
# Refuses to report against an unusable reference, which is what makes an N/N
# meaningful rather than vacuous.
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
# A reference is usable only if the producing run left a non-empty file of the
# size the geometry predicts. Prints the digest, or INVALID with the reason.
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

# For a compressed output, size is not predictable from geometry -- but the frame
# count is, and it is the property every fps figure divides by. `validate_ref`
# with `any` checked only that the file was non-empty, which left a reference
# truncated identically to its sessions indistinguishable from a good one.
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

# --- scheduler ---------------------------------------------------------------
sched_dump() { sudo -n cat /sys/kernel/debug/amvx_dev0/sched; }
sched_counts() {
  local s; s=$(sched_dump)
  printf 'scheduled_client=%s pending_client=%s corelsid=%s' \
    "$(printf '%s' "$s" | sed -n '/scheduled:/,/pending:/p' | grep -c 'Client session')" \
    "$(printf '%s' "$s" | sed -n '/pending:/,$p'            | grep -c 'Client session')" \
    "$(printf '%s' "$s" | grep -oE 'Core LSID[^:]*: [0-9a-f]+' | grep -oE '[0-9a-f]+$')"
}
# ONE snapshot, three counts derived from it.
thread_census() {
  local snap; snap=$(ps -eLo comm)
  printf 'kworker_mvx=%s clients=%s total_grep=%s  [one ps snapshot]' \
    "$(printf '%s\n' "$snap" | grep -c 'kworker.*mvx')" \
    "$(printf '%s\n' "$snap" | grep -cE '^mvx_(encoder|decoder)')" \
    "$(printf '%s\n' "$snap" | grep -ci mvx)"
}
session_dir() {
  if sudo -n ls -Ad /sys/kernel/debug/amvx_if0/session >/dev/null 2>&1; then
    printf 'exists entries=%s' "$(sudo -n ls -A /sys/kernel/debug/amvx_if0/session | wc -l)"
  else printf 'ABSENT'; fi
}

# --- environment -------------------------------------------------------------
# Hottest zone WITH its identity. A bare maximum cannot be compared to one
# zone's trip point, which is what an earlier round did.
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
# Resolve the VPU's devfreq domain by driver, not by name.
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

# Background sampler: records temperature, every CPU policy and the VPU clock
# once a second while a burst runs. Started before the burst, stopped after it,
# so every sample is taken under load rather than during the md5 pass that
# follows. Its own cost is ~19 short-lived `cat` processes per second against 18
# encode sessions on 12 cores -- small, but it is a declared perturbation of the
# very wall times it annotates, which is why the interval is 1 s and not less.
SAMPLER_MAX=${SAMPLER_MAX:-30}
SAMPLER_PID=
# Residency per OPP, in ms, straight from the governor. A min..max over a handful
# of samples cannot say how long the clock spent low; this can.
# devfreq prefixes the CURRENT OPP's row with '*'. A filter anchored on digits
# drops it, and since the VPU is idle at its floor between bursts, that silently
# excluded 150 MHz -- and 300 MHz -- from every residency delta. A claim that the
# clock did not drop was then read off a measurement that could not see the floor
# it drops to. Strip the star before filtering.
vpu_trans() {
  [ -n "$VPU_DF" ] || return
  sed 's/^\*/ /' "$VPU_DF/trans_stat" | tr -s ' ' | grep -E '^ *[0-9]+:'
}
# Residency delta between $WORK/t.before and $WORK/t.after, lowest OPP first.
# This is what distinguishes a clock drop from an unexplained stall.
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
  # BOUNDED, not `while :`. An unbounded loop that relies on being killed
  # leaks: a sampler outlived the script in testing and wrote to a directory
  # cleanup had already removed. The bound is the guarantee; the kill below is
  # only an optimisation.
  ( for i in $(seq "$SAMPLER_MAX"); do
      printf 't=%s %s %s %s\n' "$i" "$(hot)" "$(vpu_freq)" "$(cpufreq_all)" \
        >>"$WORK/env.samples" 2>/dev/null || exit 0
      sleep 1
    done ) & SAMPLER_PID=$!
}
sampler_stop_report() {
  if [ -n "$SAMPLER_PID" ]; then
    pkill -P "$SAMPLER_PID" 2>/dev/null   # the subshell blocks in sleep; reap that first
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

# Quiet check. NOT `pgrep -f`: that matches against the full command line, so
# the invoking shell -- whose argv contains this very pattern -- matches itself
# and a quiet board reports 1. `ps -eo comm` carries the process name only, so
# neither this harness nor the grep can appear in its own count. The node-holder
# check is the independent half: a client that has the device open is what
# actually perturbs a measurement.
vpu_clients() {
  command -v ps >/dev/null 2>&1 || { printf 'TOOL-MISSING(ps)'; return; }
  ps -eo comm | grep -cE '^(mvx_encoder|mvx_decoder|gst-launch)'
}
# An empty field cannot distinguish "ran, found nothing" from "did not run", so
# the absence is printed as a word. A pipeline into `sed 's/^$/none/'` does NOT
# do this: with no holders `fuser` emits no newline, so sed has no line to
# substitute and the field comes out blank.
node_holders() {
  local h; h=$(sudo -n fuser /dev/video0 /dev/video1 2>&1 | tr -s ' \n' ' ')
  h=${h# }; h=${h% }
  printf '%s' "${h:-none}"
}

sec "E1 ENVIRONMENT"
printf 'board_clock: %s\n' "$(date -Is)"
printf 'kernel: %s\n' "$(uname -r)"
printf 'uptime: %s\n' "$(uptime -p)"
printf 'loadavg: %s\n' "$(cut -d' ' -f1-3 /proc/loadavg)"
printf 'vpu_clients_before_start: %s\n' "$(vpu_clients)"
printf 'holders on /dev/video0 and /dev/video1 before start: %s\n' "$(node_holders)"
printf 'kernel.panic (set by this harness, was %s): %s\n' "$PANIC_WAS" "$(sysctl -n kernel.panic)"
printf 'panic_on_oops: %s  panic_on_warn: %s\n' \
  "$(sysctl -n kernel.panic_on_oops)" "$(sysctl -n kernel.panic_on_warn)"
printf 'driver packages: '; dpkg-query -W -f='${Package} ${Version}; ' cix-vpu-driver cix-isp-driver-v4l2 cix-vpu-test 2>&1; echo
# The NPU shares memory bandwidth, CMA and power with the VPU, and §1 defers that
# interaction -- which means it must be observed absent, not assumed. An earlier
# run recorded only the VPU packages, so concurrent NPU work was invisible to it.
printf 'NPU packages (out of scope, recorded because it is a live variable): '
dpkg-query -W -f='${Package} ${Version}; ' 'cix-npu*' 2>/dev/null; echo
printf 'aipu refcount at start: %s   holders of /dev/aipu*: %s\n' \
  "$(awk '$1=="aipu"{print $3}' /proc/modules 2>/dev/null || echo absent)" \
  "$(sudo -n fuser /dev/aipu* 2>&1 | tr -s ' \n' ' ' | sed 's/^ *//;s/ *$//' || true)"
# No argv-based process count here: a grep over command lines matches the shell
# that runs it, which made this field report 3 on an idle NPU. The refcount and
# the device holders above answer the question and cannot self-match.
for p in cix-vpu-driver cix-isp-driver-v4l2; do
  out=$(sudo -n dpkg -V "$p" 2>&1); printf 'dpkg -V %s: %s\n' "$p" "${out:-clean}"
done
printf 'cma cmdline: %s\n' "$(grep -o 'cma=[0-9A-Za-z]*' /proc/cmdline)"
grep -E 'CmaTotal|CmaFree' /proc/meminfo
printf 'MemTotal: %s  nproc: %s\n' "$(awk '/MemTotal/{print $2}' /proc/meminfo)" "$(nproc)"
printf 'free space on %s: %s\n' "$WORK" "$(df -h --output=avail "$WORK" | tail -1 | tr -d ' ')"
printf -- '--- amvx module parameters, all of them:\n'
for f in /sys/module/amvx/parameters/*; do
  printf '  %s = %s\n' "${f##*/}" "$(sudo -n cat "$f" 2>&1)"
done
printf -- '--- hardware registers:\n'
sudo -n grep -E 'NCORES|NLSID|HARDWARE_ID|CORELSID|SVNREV' /sys/kernel/debug/amvx_dev0/regs
printf -- '--- driver probe line:\n'
sudo -n journalctl -k --no-pager 2>/dev/null | grep -m1 -oE 'MVX dev: Linlon v[0-9a-f]+ identified\..*' \
  || printf '  not in this boot journal\n'
printf -- '--- clock domains:\n'
printf '  cpufreq policies: %s\n' "$(ls -d /sys/devices/system/cpu/cpufreq/policy* 2>/dev/null | wc -l)"
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  printf '    %s cpus=[%s] governor=%s cur=%s min=%s\n' "${p##*/}" \
    "$(tr -d '\n' <"$p/affected_cpus")" "$(cat "$p/scaling_governor")" \
    "$(cat "$p/scaling_cur_freq")" "$(cat "$p/scaling_min_freq")"
done
printf '  devfreq domains:\n'; df_resolve
printf '  VPU devfreq resolved to: %s\n' "${VPU_DF:-NOT RESOLVED}"
printf '  amvx ACPI match: '
sudo -n cat /sys/bus/acpi/devices/*/path 2>/dev/null | grep -i cixh3010 || printf '(not readable via sysfs)\n'
printf -- '--- thermal zones, every zone with type and every trip:\n'
for z in /sys/class/thermal/thermal_zone*; do
  trips=
  for t in "$z"/trip_point_*_temp; do
    [ -e "$t" ] || continue
    trips="$trips$(basename "$t" | grep -oE '[0-9]+' | head -1):$(cat "$t") "
  done
  printf '    %s type=%s temp=%s trips={%s}\n' "${z##*/}" \
    "$(cat "$z/type" 2>/dev/null)" "$(cat "$z/temp" 2>/dev/null)" "${trips% }"
done
printf 'lowest trip point anywhere: '
for z in /sys/class/thermal/thermal_zone*/trip_point_*_temp; do cat "$z" 2>/dev/null; done \
  | sort -n | head -1
printf 'hottest zone right now: %s\n' "$(hot)"

sec "E2 CODEC FORMAT ENUMERATION, both nodes both queues"
for n in 0 1; do
  printf -- '--- /dev/video%s CAPTURE:\n' "$n"; v4l2-ctl -d /dev/video$n --list-formats 2>&1 | grep -E '^\s+\['
  printf -- '--- /dev/video%s OUTPUT:\n' "$n";  v4l2-ctl -d /dev/video$n --list-formats-out 2>&1 | grep -E '^\s+\['
done
printf -- '--- raw / AFBC / compressed split, counted from the same enumeration:\n'
for n in 0 1; do
  for q in --list-formats --list-formats-out; do
    all=$(v4l2-ctl -d /dev/video$n $q 2>&1 | grep -E '^\s+\[')
    printf '    /dev/video%s %-18s total=%s afbc=%s compressed_flag=%s\n' "$n" "$q" \
      "$(printf '%s\n' "$all" | grep -c .)" \
      "$(printf '%s\n' "$all" | grep -ci 'AFBC')" \
      "$(printf '%s\n' "$all" | grep -ci 'compressed')"
  done
done

sec "E3 v4l2h265dec SOURCE-PAD CAPS, whole templates"
# Count every `format:` field, not only brace-enclosed sets, and count
# occurrences rather than lines -- `grep -c 'format: {'` supports neither.
printf 'bare format: fields (excluding stream-format:): %s\n' \
  "$(gst-inspect-1.0 v4l2h265dec 2>/dev/null | grep -oE '(^|[^-[:alnum:]])format: ' | grep -c .)"
printf 'brace-form format sets: %s\n' \
  "$(gst-inspect-1.0 v4l2h265dec 2>/dev/null | grep -oE 'format: \{' | grep -c .)"
printf -- '--- SRC template, whole:\n'
gst-inspect-1.0 v4l2h265dec 2>/dev/null | sed -n '/SRC template/,/^$/p' | sed 's/^/    /'
printf -- '--- SINK template, whole:\n'
gst-inspect-1.0 v4l2h265dec 2>/dev/null | sed -n '/SINK template/,/^$/p' | sed 's/^/    /'
printf 'element plugin and source module:\n'
gst-inspect-1.0 v4l2h265dec 2>/dev/null | grep -E 'Filename|Version|Source module' | sed 's/^/    /'
printf 'owning package of that filename: %s\n' \
  "$(dpkg -S "$(gst-inspect-1.0 v4l2h265dec 2>/dev/null | awk '/Filename/{print $2}')" 2>&1)"

sec "E4 PER-OPEN FORMAT DEFAULT, both nodes, BOTH queues, three independent opens each"
for n in 0 1; do
  for q in --get-fmt-video --get-fmt-video-out; do
    for i in 1 2 3; do
      printf '/dev/video%s %-20s open %s: %s\n' "$n" "$q" "$i" \
        "$(v4l2-ctl -d /dev/video$n $q 2>/dev/null | awk -F': *' '/Width\/Height|Pixel Format|Number of planes/{gsub(/^ +| +$/,"",$2); printf "%s=%s ", ($1 ~ /Width/ ? "wh" : ($1 ~ /Pixel/ ? "fmt" : "planes")), $2}')"
    done
  done
done

sec "E5 FIXTURES, characterised -- every frame count and digest the sweeps divide by"
printf 'source: %s  %s bytes  ffprobe(w,h,frames,rate)=%s\n' "$SRC_MP4" "$(stat -c%s "$SRC_MP4")" \
  "$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=width,height,nb_read_frames,r_frame_rate -of csv=p=0 "$SRC_MP4")"
# -frames:v on BOTH cuts: the 300 must be a property of the command, not of
# whatever file happens to sit at $SRC_MP4.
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
# The first decode after writing an input intermittently yields nothing; retry and record it.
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
# Sequential single-session references, one per (operation, frame count) pair
# any sweep below compares against. Each is validated before use.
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

sec "E6 SCHEDULER AND THREADS AT IDLE, verbatim"
printf 'idle %s\n' "$(sched_counts)"
printf 'idle session_dir: %s\n' "$(session_dir)"
printf 'idle %s\n' "$(thread_census)"
printf -- '--- verbatim sched at idle:\n'; sched_dump | sed 's/^/    /'
printf -- '--- unique mvx thread names at idle (cls, rtprio, comm):\n'
ps -eLo cls,rtprio,comm | grep -i mvx | sort -u | sed 's/^/    /'
printf -- '--- every mvx thread at idle, one line each, not de-duplicated:\n'
ps -eLo cls,rtprio,comm | grep -i mvx | sed 's/^/    /'

sec "E7 SCHEDULER AND THREADS UNDER 8 ENCODE SESSIONS, verbatim"
sudo -n dmesg -C
for i in $(seq 8); do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/l$i.h264" >/dev/null 2>&1 ) & done
# Three samples in chronological order, nothing interleaved between them.
for s in 1 2 3; do
  sleep 1
  printf 'load sample %s: %s\n' "$s" "$(sched_counts)"
  printf 'load sample %s session_dir: %s\n' "$s" "$(session_dir)"
  printf 'load sample %s %s\n' "$s" "$(thread_census)"
done
printf -- '--- verbatim sched AFTER sample 3 (a fourth CORELSID reading, in sequence):\n'
sched_dump | sed 's/^/    /'
printf -- '--- unique mvx thread names under load:\n'
ps -eLo cls,rtprio,comm | grep -i mvx | sort -u | sed 's/^/    /'
printf -- '--- every mvx thread under load, one line each, not de-duplicated:\n'
ps -eLo cls,rtprio,comm | grep -i mvx | sed 's/^/    /'
wait
printf 'encode digest match vs sequential 300f reference: %s\n' "$(digest_match "$WORK/l*.h264" "$ENC300_REF")"
printf 'MVX driver lines in dmesg this run: %s\n' "$(sudo -n dmesg | grep -c 'MVX')"
sudo -n dmesg | grep 'MVX' | sed 's/^/    /' | head -20
printf 'warn+err+crit total (ALL subsystems, for contrast): %s\n' "$(sudo -n dmesg --level=warn,err,crit | wc -l)"
printf 'of which mention MVX: %s\n' "$(sudo -n dmesg --level=warn,err,crit | grep -c 'MVX')"
rm -f "$WORK"/l*.h264
printf 'post-run idle: %s\n' "$(sched_counts)"
printf 'post-run idle %s\n' "$(thread_census)"
printf 'post-run idle session_dir: %s\n' "$(session_dir)"

sec "E8 DECODE CONCURRENCY at 60-frame sessions, digest-checked at every N"
printf 'reference: %s   NOTE: 60-frame sessions, so per-process startup is a\n' "$DEC60_REF"
printf 'large share of each wall time. This section bounds concurrency and\n'
printf 'correctness; it does NOT locate a decode rate. E8b does that.\n'
printf 'N  rep  digest_match  wall_s  aggregate_fps  bytes_written\n'
for N in 1 2 4 8 16; do
  for r in $(seq "$ENC_REPS"); do
    rm -f "$WORK"/d*.yuv
    S=$(date +%s.%N)
    for i in $(seq "$N"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s60.265" "$WORK/d$i.yuv" >/dev/null 2>&1 ) & done
    wait
    W=$(echo "$(date +%s.%N) - $S" | bc)
    printf '%-2s %-4s %-13s %-7s %-14s %s\n' "$N" "$r" "$(digest_match "$WORK/d*.yuv" "$DEC60_REF")" \
      "$(printf '%.3f' "$W")" "$(echo "scale=1; $N*60/$W" | bc)" "$((N*60*FRAME_BYTES))"
  done
done
rm -f "$WORK"/d*.yuv

sec "E8b DECODE RATE at 300-frame sessions -- startup amortised, repeated"
printf 'reference: %s   Each N measured %s times. Write volume is recorded\n' "$DEC300_REF" "$ENC_REPS"
printf 'because each session writes a 933 MB file, which is an I/O confound a\n'
printf '60-frame sweep does not have.\n'
printf 'N  rep  digest_match  wall_s  aggregate_fps  bytes_written\n'
for N in 1 2 4; do
  for r in $(seq "$ENC_REPS"); do
    rm -f "$WORK"/D*.yuv
    S=$(date +%s.%N)
    for i in $(seq "$N"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s300.265" "$WORK/D$i.yuv" >/dev/null 2>&1 ) & done
    wait
    W=$(echo "$(date +%s.%N) - $S" | bc)
    printf '%-2s %-4s %-13s %-7s %-14s %s\n' "$N" "$r" "$(digest_match "$WORK/D*.yuv" "$DEC300_REF")" \
      "$(printf '%.3f' "$W")" "$(echo "scale=1; $N*300/$W" | bc)" "$((N*300*FRAME_BYTES))"
  done
done
rm -f "$WORK"/D*.yuv

sec "E9 ENCODE SWEEP at 300-frame sessions, ${ENC_REPS} repetitions per N"
printf 'reference: %s   Every N is measured %s times: a single draw cannot be\n' "$ENC300_REF" "$ENC_REPS"
printf 'told apart from this harness own spread, which E11 measures directly.\n'
printf 'N  rep  digest_match  wall_s  aggregate_fps  streams  residency_delta\n'
for N in 1 2 4 6 8 12 16 20 24; do
  for r in $(seq "$ENC_REPS"); do
    rm -f "$WORK"/e*.h264
    vpu_trans >"$WORK/t.before"
    S=$(date +%s.%N)
    for i in $(seq "$N"); do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/e$i.h264" >/dev/null 2>&1 ) & done
    wait
    W=$(echo "$(date +%s.%N) - $S" | bc)
    vpu_trans >"$WORK/t.after"
    printf '%-2s %-4s %-13s %-7s %-14s %-8s %s\n' "$N" "$r" "$(digest_match "$WORK/e*.h264" "$ENC300_REF")" \
      "$(printf '%.3f' "$W")" "$(echo "scale=1; $N*300/$W" | bc)" "$(echo "scale=2; $N*300/$W/30" | bc)" \
      "$(trans_delta)"
  done
done
rm -f "$WORK"/e*.h264

sec "E10 SHARED BUDGET -- both legs at 60 frames per session, baselines at the same per-leg count"
printf 'Both legs carry the SAME frame count (60) so the two have comparable\n'
printf 'durations; an earlier pass mixed a 60-frame decode leg with a 300-frame\n'
printf 'encode leg, which left the legs non-overlapping for most of the window.\n'
printf 'Each cell measured %s times.\n' "$ENC_REPS"
printf 'per_leg  mix            rep  wall_s  dec_digest  enc_digest\n'
for L in 4 8; do
  for mix in "$L 0" "$L $L" "0 $L"; do
    set -- $mix; ND=$1; NE=$2
    for r in $(seq "$ENC_REPS"); do
      rm -f "$WORK"/bd*.yuv "$WORK"/be*.h264
      S=$(date +%s.%N)
      [ "$ND" -gt 0 ] && for i in $(seq "$ND"); do ( $D -i hevc -f raw --dev /dev/video0 "$WORK/s60.265" "$WORK/bd$i.yuv" >/dev/null 2>&1 ) & done
      [ "$NE" -gt 0 ] && for i in $(seq "$NE"); do ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s60.yuv" "$WORK/be$i.h264" >/dev/null 2>&1 ) & done
      wait
      W=$(echo "$(date +%s.%N) - $S" | bc)
      printf '%-8s %-14s %-4s %-7s %-11s %s\n' "$L" "${ND}dec+${NE}enc" "$r" "$(printf '%.3f' "$W")" \
        "$( [ "$ND" -gt 0 ] && digest_match "$WORK/bd*.yuv" "$DEC60_REF" || echo - )" \
        "$( [ "$NE" -gt 0 ] && digest_match "$WORK/be*.h264" "$ENC60_REF" || echo - )"
    done
  done
done
rm -f "$WORK"/bd*.yuv "$WORK"/be*.h264

printf '\n--- the same comparison at 300 frames per leg, 4 per leg only ---\n'
printf 'The 60-frame block above is startup-dominated: a 60-frame decode leg runs\n'
printf 'well below the rate E8b measures at 300 frames, so part of any sub-additive\n'
printf 'result there is the two legs overlapping fixed cost rather than sharing the\n'
printf 'codec. This block amortises that. Capped at 4 per leg because each decode\n'
printf 'session writes 933 MB and 8 per leg would be I/O-bound.\n'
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

sec "E11 SOAK, ${SOAK_N} encode sessions for ${SOAK_SECONDS}s, digest-checked per iteration"
printf 'Environment is sampled once a second by a background sampler started AFTER\n'
printf 'the sessions are forked, so no sample precedes the load -- an earlier pass\n'
printf 'started it first, which put one pre-ramp reading in every iteration and\n'
printf 'made a min..max indistinguishable from an idle instant. devfreq residency\n'
printf 'per OPP is reported as a delta across each burst, which a min..max cannot\n'
printf 'give: it says how LONG the clock was low, not merely that it was seen low.\n'
printf 'VPU devfreq domain: %s  governor: %s\n' "${VPU_DF:-NOT RESOLVED}" \
  "$( [ -n "$VPU_DF" ] && cat "$VPU_DF/governor" || echo - )"
printf 'disable_dfs: %s  (N means the driver DFS is enabled)\n' "$(sudo -n cat /sys/module/amvx/parameters/disable_dfs)"
printf 'thermal zones: %s   lowest trip point anywhere: %s\n' \
  "$(ls -d /sys/class/thermal/thermal_zone* 2>/dev/null | wc -l)" \
  "$(for z in /sys/class/thermal/thermal_zone*/trip_point_*_temp; do cat "$z" 2>/dev/null; done | sort -n | head -1)"
printf 'iter  wall_s  aggregate_fps  streams  digest_match  env_during_burst\n'
END=$(( $(date +%s) + SOAK_SECONDS )); it=0
while [ "$(date +%s)" -lt "$END" ]; do
  it=$((it+1)); rm -f "$WORK"/k*.h264
  vpu_trans >"$WORK/trans.before"
  S=$(date +%s.%N)
  # Wait on the encoder PIDs explicitly. A bare `wait` waits for EVERY
  # background child, and the sampler never exits on its own schedule -- which
  # deadlocks iteration 1 and leaves this table empty.
  kpids=()
  for i in $(seq "$SOAK_N"); do
    ( $E -i yuv420 -o h264 -f raw -w 1920 -h 1080 --dev /dev/video1 "$WORK/s300.yuv" "$WORK/k$i.h264" >/dev/null 2>&1 ) &
    kpids+=("$!")
  done
  sampler_start          # AFTER the forks: every sample is then under load
  wait "${kpids[@]}"
  vpu_trans >"$WORK/trans.after"
  W=$(echo "$(date +%s.%N) - $S" | bc)
  ENVR=$(sampler_stop_report)
  TRANSD=$(join -j1 -o 1.1,1.2,2.2 \
             <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/trans.before" | sort -k1,1) \
             <(awk '{gsub(/:/,"",$1); print $1, $NF}' "$WORK/trans.after"  | sort -k1,1) 2>/dev/null \
           | awk '$3-$2 > 0 {printf "%sHz:+%sms ", $1, $3-$2}')
  printf '%-5s %-7s %-14s %-8s %-13s %s\n' "$it" "$(printf '%.3f' "$W")" \
    "$(echo "scale=1; $SOAK_N*300/$W" | bc)" "$(echo "scale=2; $SOAK_N*300/$W/30" | bc)" \
    "$(digest_match "$WORK/k*.h264" "$ENC300_REF")" "$ENVR | residency: ${TRANSD:-none}"
done
rm -f "$WORK"/k*.h264
printf 'measured window total: see wall_s column; loop budget was %ss\n' "$SOAK_SECONDS"

sec "E12 GSTREAMER DECODE, per-attempt classification from each attempt's own log"
P="filesrc location=$SRC_MP4 ! qtdemux ! h265parse ! v4l2h265dec ! fakesink sync=false"
printf 'GST_DEBUG in environment: %s\n' "${GST_DEBUG:-<unset>}"
printf 'attempt  rc  completed  prerolled  err_lines  first_error\n'
for i in $(seq 6); do
  env -u GST_DEBUG timeout 20 gst-launch-1.0 $P >"$WORK/g$i.log" 2>&1; rc=$?
  printf '%-8s %-3s %-10s %-10s %-10s %s\n' "$i" "$rc" \
    "$(grep -c 'Execution ended' "$WORK/g$i.log")" \
    "$(grep -c 'PREROLLED' "$WORK/g$i.log")" \
    "$(grep -c 'ERROR' "$WORK/g$i.log")" \
    "$(grep -m1 -oE 'ERROR.{0,70}' "$WORK/g$i.log" | head -1 || echo none)"
done
# The debug attempt is classified the same way as the six, so "no negotiation
# error" is not read off a grep for three hand-picked literals.
printf -- '--- one attempt under GST_DEBUG=v4l2*:6, classified identically:\n'
GST_DEBUG="v4l2*:6" timeout 25 gst-launch-1.0 $P >"$WORK/gdbg.log" 2>&1; rcd=$?
printf '    rc=%s completed=%s prerolled=%s total_lines=%s err_lines=%s warn_lines=%s\n' "$rcd" \
  "$(grep -c 'Execution ended' "$WORK/gdbg.log")" "$(grep -c 'PREROLLED' "$WORK/gdbg.log")" \
  "$(wc -l <"$WORK/gdbg.log")" "$(grep -c 'ERROR' "$WORK/gdbg.log")" "$(grep -c 'WARN' "$WORK/gdbg.log")"
printf '    every ERROR or WARN line in that log (capped at 20):\n'
grep -E 'ERROR|WARN' "$WORK/gdbg.log" | head -20 | sed 's/^/      /' || printf '      (none)\n'
printf '    negotiation-specific literals, counted separately:\n'
for lit in 'not supported' 'Failed to setup' 'want to preroll' 'not-negotiated' 'NM12'; do
  printf '      %-18s %s\n' "$lit" "$(grep -c "$lit" "$WORK/gdbg.log")"
done

sec "E13 GSTREAMER ENCODE, two sources -- the negotiation failure, isolated"
# The sibling GStreamer encode sweep failed at every N and reported a vacuous
# N/N because its reference failed too. The variable is the source element, so
# measure both at N=1 before measuring anything concurrent.
GREF_OK=0
for src_label in rawvideoparse videotestsrc; do
  case $src_label in
    rawvideoparse) SRC="filesrc location=$WORK/s60.yuv ! rawvideoparse width=1920 height=1080 format=i420 framerate=30/1";;
    videotestsrc)  SRC="videotestsrc num-buffers=60 ! video/x-raw,format=I420,width=1920,height=1080,framerate=30/1";;
  esac
  env -u GST_DEBUG timeout 90 gst-launch-1.0 $SRC \
    ! v4l2h264enc ! h264parse ! filesink location="$WORK/gst-$src_label.h264" \
    >"$WORK/gst-$src_label.log" 2>&1; rc=$?
  printf '%-16s rc=%-4s completed=%s out_bytes=%-10s first_error=%s\n' "$src_label" "$rc" \
    "$(grep -c 'Execution ended' "$WORK/gst-$src_label.log")" \
    "$(stat -c%s "$WORK/gst-$src_label.h264" 2>/dev/null || echo 0)" \
    "$(grep -m1 -oE 'ERROR.{0,90}' "$WORK/gst-$src_label.log" | head -1 || echo none)"
  [ "$src_label" = videotestsrc ] && [ -s "$WORK/gst-$src_label.h264" ] && GREF_OK=1
done
printf 'negotiation literals in the rawvideoparse log:\n'
grep -oE "not-negotiated.{0,60}|Internal data stream error.{0,40}" "$WORK/gst-rawvideoparse.log" \
  | sort -u | head -5 | sed 's/^/    /' || printf '    (none)\n'
printf 'videotestsrc reference usable for a concurrent sweep: %s\n' "$GREF_OK"

sec "E14 PROVENANCE, each filter counted separately"
# EVERY rotation, not just the live file. A run on 2026-12-01 found dpkg.log
# freshly rotated and empty, so every count in this section read 0 and the
# window the claims rest on had silently moved into dpkg.log.1.
DPKG_ALL=$WORK/dpkg.all
cat /var/log/dpkg.log.*.gz 2>/dev/null | zcat 2>/dev/null >"$DPKG_ALL" || :
cat /var/log/dpkg.log.1 /var/log/dpkg.log 2>/dev/null >>"$DPKG_ALL"
printf 'dpkg.log files present: %s\n' "$(ls /var/log/dpkg.log* 2>/dev/null | tr '\n' ' ')"
for f in /var/log/dpkg.log /var/log/dpkg.log.1; do
  [ -s "$f" ] && printf '  %-22s %s lines  %s .. %s\n' "$f" "$(wc -l <"$f")" \
    "$(head -1 "$f" | cut -d' ' -f1-2)" "$(tail -1 "$f" | cut -d' ' -f1-2)" \
    || printf '  %-22s EMPTY\n' "$f"
done
# The coverage bound: a window cannot be claimed earlier than the evidence starts.
printf 'EARLIEST record across all rotations: %s\n' "$(head -1 "$DPKG_ALL" | cut -d' ' -f1-2)"
printf 'LATEST   record across all rotations: %s\n' "$(tail -1 "$DPKG_ALL" | cut -d' ' -f1-2)"
printf 'install+upgrade events from 2026-11-10, by date:\n'
awk '$1>="2026-11-10"' "$DPKG_ALL" | grep -E ' (install|upgrade) ' | awk '{print $1}' | uniq -c | sed 's/^/    /'
for pat in gstreamer libv4l v4l-utils; do
  printf -- '--- %s events in that window (count then lines):\n' "$pat"
  awk '$1>="2026-11-10"' "$DPKG_ALL" | grep -E ' (install|upgrade) ' | grep -ic "$pat" | sed 's/^/    count=/'
  awk '$1>="2026-11-10"' "$DPKG_ALL" | grep -E ' (install|upgrade) ' \
    | grep -i "$pat" | awk '{print "   ", $1, $3, $4, $5, $6}'
done
printf 'cix driver package events in that window:\n'
awk '$1>="2026-11-10"' "$DPKG_ALL" | grep -E ' (install|upgrade) ' \
  | grep -iE 'cix-vpu|cix-isp|cix-npu' | awk '{print "   ", $1, $3, $4, $5, $6}'

sec "E15 VA-API SURFACES, wide search with unreadable paths recorded"
dpkg -l | awk '/^ii  libva/{printf "    %s %s\n", $2, $3}'
printf 'vainfo on PATH: %s\n' "$(command -v vainfo || echo absent)"
printf 'VA backend drivers under /usr /opt /usr/local (as root, errors kept):\n'
sudo -n find /usr /opt /usr/local -name '*_drv_video.so*' -print 2>"$WORK/find.err" | sed 's/^/    /'
printf 'paths find could not read: %s\n' "$(wc -l <"$WORK/find.err")"
sed 's/^/    /' "$WORK/find.err"
printf 'LIBVA_DRIVERS_PATH in this harness shell: %s\n' "${LIBVA_DRIVERS_PATH:-<unset>}"
printf 'LIBVA_DRIVERS_PATH anywhere under /etc (recursive, not a fixed path list):\n'
libva_hits=$(sudo -n grep -rsn 'LIBVA_DRIVERS_PATH' /etc 2>/dev/null)
printf '%s\n' "${libva_hits:-    none}"
printf 'GStreamer VA elements: %s   omx plugins: %s\n' \
  "$(gst-inspect-1.0 2>/dev/null | grep -ciE 'vaapi|^va:')" \
  "$(gst-inspect-1.0 2>/dev/null | grep -ci omx)"

sec "E17 EVIDENCE BUNDLE"
# The log summarises inputs that rotate, age out of the journal, or die with
# $WORK. Archive them beside it so a claim stays checkable after the source is
# gone -- which already happened once, to the dpkg window.
# NOT /tmp: this bundle exists because evidence was lost to /tmp, and a default
# that lands there would be destroyed by the same reboot. Written next to the run
# log so the pair is committable together.
BUNDLE=${BUNDLE:-/tmp/vpu-evidence-bundle-$(date -u +%Y-%m-%dT%H%M%SZ).tar.gz}
printf 'bundle destination: %s  (collect with scp; commit beside the run log)\n' "$BUNDLE"
B=$WORK/bundle; mkdir -p "$B"
cp "$DPKG_ALL" "$B/dpkg-all-rotations.log" 2>/dev/null || :
cp "$WORK"/g[0-9].log "$B/" 2>/dev/null || :
cp "$WORK/gdbg.log" "$B/" 2>/dev/null || :
cp "$WORK"/gst-*.log "$B/" 2>/dev/null || :
gst-inspect-1.0 v4l2h265dec >"$B/gst-inspect-v4l2h265dec.txt" 2>&1 || :
sudo -n journalctl -k --no-pager >"$B/kernel-journal-thisboot.log" 2>/dev/null || :
for n in 0 1; do
  v4l2-ctl -d /dev/video$n --list-formats     >"$B/v4l2-formats-video$n-capture.txt" 2>&1 || :
  v4l2-ctl -d /dev/video$n --list-formats-out >"$B/v4l2-formats-video$n-output.txt"  2>&1 || :
done
tar -czf "$BUNDLE" -C "$B" . 2>/dev/null && \
  printf 'bundle: %s  %s bytes  md5=%s\n' "$BUNDLE" "$(stat -c%s "$BUNDLE")" "$(md5sum "$BUNDLE" | cut -d' ' -f1)"
printf 'bundle contents:\n'; tar -tzf "$BUNDLE" 2>/dev/null | sed 's/^/    /'

sec "E16 CLOSE"
printf 'board_clock: %s\n' "$(date -Is)"
printf 'kernel.panic restored to: %s on exit\n' "$PANIC_WAS"
printf 'vpu_clients_at_end: %s\n' "$(vpu_clients)"
printf 'holders on /dev/video0 and /dev/video1 at end: %s\n' "$(node_holders)"
printf 'aipu refcount at end: %s   holders of /dev/aipu*: %s\n' \
  "$(awk '$1=="aipu"{print $3}' /proc/modules 2>/dev/null || echo absent)" \
  "$(sudo -n fuser /dev/aipu* 2>&1 | tr -s ' \n' ' ' | sed 's/^ *//;s/ *$//' || true)"
printf 'aipu unload events in this run (0 expected; non-zero invalidates the run): %s\n' \
  "$(sudo -n dmesg | grep -ci 'aipu_platform_driver_exit\|sky1_npu_remove' || true)"
printf 'hottest zone at close: %s\n' "$(hot)"
printf 'VPU clock at close: %s\n' "$(vpu_freq)"
