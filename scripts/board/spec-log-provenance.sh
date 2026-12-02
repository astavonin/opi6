#!/usr/bin/env bash
# Check that every pasted output line in a fact-contract spec came from a run
# log that the containing §5 row actually names.
#
# WHY this exists, and why it does NOT concatenate the logs: four runs of
# vpu-evidence.sh share nearly every output line, so asking "does this line
# appear in ANY run log" passes a line pasted from the wrong run and only
# catches invention. That is not a theoretical gap -- a union check passed
# three cpufreq values and a zone temperature pasted from run 3 into a row
# labelled run 4, which falsified the claim resting on them. Each row's block
# is therefore checked against the logs for the runs its `Harness section:`
# field names, and nothing else.
#
# Usage: spec-log-provenance.sh <spec.md> [log-dir]
# Exit:  0 clean, 1 wrong-run paste found, 2 bad invocation.

set -uo pipefail

SPEC=${1:-}
LOGDIR=${2:-"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/logs"}

[ -n "$SPEC" ] && [ -r "$SPEC" ] || {
  printf 'usage: %s <spec.md> [log-dir]\n' "${0##*/}" >&2; exit 2; }
[ -d "$LOGDIR" ] || { printf 'not a directory: %s\n' "$LOGDIR" >&2; exit 2; }

SPEC="$SPEC" LOGDIR="$LOGDIR" python3 - <<'PY'
import os, re, sys, glob

spec_path = os.environ['SPEC']
logdir    = os.environ['LOGDIR']

# Runs are ordered by the timestamp in the filename, so "run 1" is the oldest.
# Nothing else in the tree records the mapping, and the spec cites runs by
# ordinal rather than by filename.
paths = sorted(glob.glob(os.path.join(logdir, 'vpu-evidence-*.log')))
if not paths:
    print(f'no vpu-evidence-*.log under {logdir}', file=sys.stderr); sys.exit(2)
runs = {i + 1: p for i, p in enumerate(paths)}
lines = {n: set(l.strip() for l in open(p, errors='replace'))
         for n, p in runs.items()}

print(f'{len(runs)} run log(s) under {logdir}:')
for n, p in runs.items():
    print(f'  run {n}: {os.path.basename(p)}')

spec = open(spec_path, errors='replace').read().split('\n')

rows, cur = [], None
for i, l in enumerate(spec, 1):
    m = re.match(r'^### (V\d+) ', l)
    if m:
        cur = {'id': m.group(1), 'start': i, 'harness': ''}
        rows.append(cur)
    elif cur and l.startswith('**Harness section:**'):
        cur['harness'] = l
for n, r in enumerate(rows):
    r['end'] = rows[n + 1]['start'] - 1 if n + 1 < len(rows) else len(spec)

def named_runs(field):
    """Runs the row claims its output came from. Plural forms first: a row
    saying 'runs 2 and 3' also contains the substring 'run 2'."""
    if re.search(r'\ball four runs\b|\bfour runs\b', field):
        return set(runs)
    named = set()
    for m in re.finditer(r'runs ([\d, ]*\d)(?:\s+and\s+(\d))?', field):
        named |= {int(x) for x in re.findall(r'\d', m.group(0))}
    for m in re.finditer(r'run (\d)', field):
        named.add(int(m.group(1)))
    return {n for n in named if n in runs}

bad = 0
skipped = []
for r in rows:
    want = named_runs(r['harness'])
    if not want:
        skipped.append(r['id']); continue
    infence = False
    for i in range(r['start'], r['end'] + 1):
        l = spec[i - 1]
        if l.lstrip().startswith('```'):
            infence = not infence; continue
        if infence or not l.startswith('    '):
            continue
        s = l.strip()
        if not s:
            continue
        where = {n for n in runs if s in lines[n]}
        # Absent from every log: a non-harness row, or a block the row declares
        # as altered. Provenance is not what decides those -- SR10's excerpt
        # rule does, and a human reads that.
        if not where or (where & want):
            continue
        bad += 1
        print(f'\n!! {r["id"]} names run(s) {sorted(want)} but line {i} '
              f'exists only in run(s) {sorted(where)}:')
        print(f'   {s[:160]}')

if skipped:
    print(f'\nrows with no run named in Harness section (not checked): '
          f'{", ".join(skipped)}')
print(f'\nwrong-run pasted lines: {bad}')
sys.exit(1 if bad else 0)
PY
