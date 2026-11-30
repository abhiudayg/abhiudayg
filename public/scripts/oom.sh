#!/usr/bin/env bash
# The kernel picks the victim — see who it would pick next. Prints the last
# thing the OOM killer confessed to, then ranks every running process by
# oom_score (the number that decides who dies first). --demo triggers a real
# sandboxed kill inside a 200 MB cgroup so you can watch the confession land.
set -euo pipefail

DEMO=0
[ "${1:-}" = "--demo" ] && DEMO=1

echo "== the confession (recent OOM kills) =="
if command -v journalctl >/dev/null; then
  journalctl -k --since "7 days ago" 2>/dev/null | grep -iE "out of memory|killed process" | tail -5 || true
fi
dmesg -T 2>/dev/null | grep -iE "out of memory|killed process" | tail -5 || true

echo
echo "== who dies first (oom_score, worst 10) =="
for p in /proc/[0-9]*; do
  [ -r "$p/oom_score" ] && echo "$(cat "$p/oom_score") $(cat "$p/comm" 2>/dev/null) pid=$(basename "$p")"
done | sort -rn | head -10

echo
echo "your own oom_score_adj lives at /proc/\$\$/oom_score_adj — set +1000 to volunteer, -1000 to hide."

if [ "$DEMO" -eq 1 ]; then
  if [ "$(id -u)" -ne 0 ]; then
    echo "demo needs root — run: curl -fsSL https://abhiudayg.dev/scripts/oom.sh | sudo bash -s -- --demo" >&2
    exit 1
  fi
  command -v systemd-run >/dev/null || { echo "demo needs systemd-run (cgroup v2)" >&2; exit 1; }
  command -v python3    >/dev/null || { echo "demo needs python3 (it's the hog — nothing else gets touched)" >&2; exit 1; }
  echo
  echo "== demo: a hog in a 200 MB cgroup gets the verdict =="
  systemd-run --scope --quiet -p MemoryMax=200M \
    python3 -c 'x = bytearray(400 * 1024 * 1024)' 2>&1 || true
  sleep 1
  echo
  echo "the confession:"
  journalctl -k -n 20 --no-pager 2>/dev/null | grep -iE "out of memory|killed process" | tail -3 || \
    dmesg -T 2>/dev/null | grep -iE "out of memory|killed process" | tail -3 || true
  echo
  echo "exit 137 = 128 + 9 = SIGKILL. the kernel never asked you."
fi
