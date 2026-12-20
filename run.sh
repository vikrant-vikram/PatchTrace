#!/usr/bin/env bash
#
# PatchTrace PoV — one-command launcher.
#
#   ./run.sh --file FILE                 verify one Python function slice
#   ./run.sh --compare VULN REPAIRED     differential proof (vulnerable vs repaired)
#   ./run.sh --help                      full help
#   ./run.sh --scope                     scope of use
#   ./run.sh --self-test                 built-in self-check
#
# The slice runs REAL (actually executes the injected command / code / read /
# query) inside a throwaway, fully confined container:
#   - no network            (--network none)
#   - read-only root fs     (--read-only, writable scratch only on a /tmp tmpfs)
#   - all capabilities dropped, no privilege escalation
#   - cpu / memory / pid caps, auto-removed after the run
# The engine ships as compiled bytecode only.
#
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE="${PATCHTRACE_IMAGE:-patchtrace-pov:latest}"

command -v docker >/dev/null 2>&1 || { echo "ERROR: Docker is required (install Docker, then re-run)." >&2; exit 3; }

# Build the image once (first run, or after an update).
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "[build] building $IMAGE (first run only) ..." >&2
  docker build -q -t "$IMAGE" "$HERE" >&2
fi

HARDEN=(--rm --interactive
        --network none
        --read-only
        --cap-drop ALL
        --security-opt no-new-privileges
        --pids-limit 256
        --memory 512m --memory-swap 512m
        --cpus 1
        --tmpfs /tmp:rw,nosuid,nodev,size=128m)

MOUNTS=()
ARGS=()
i=1
argv=("$@")
n=$#
while (( i <= n )); do
  a="${argv[$((i-1))]}"
  case "$a" in
    --file)
      f="${argv[$i]}"; abs="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")"
      MOUNTS+=(-v "$abs":/work/input.py:ro)
      ARGS+=(--file /work/input.py); i=$((i+2));;
    --compare)
      a1="${argv[$i]}"; a2="${argv[$((i+1))]}"
      abs1="$(cd "$(dirname "$a1")" && pwd)/$(basename "$a1")"
      abs2="$(cd "$(dirname "$a2")" && pwd)/$(basename "$a2")"
      MOUNTS+=(-v "$abs1":/work/vuln.py:ro -v "$abs2":/work/repaired.py:ro)
      ARGS+=(--compare /work/vuln.py /work/repaired.py); i=$((i+3));;
    --corpus)
      d="${argv[$i]}"; absd="$(cd "$d" && pwd)"
      MOUNTS+=(-v "$absd":/work/corpus:ro)
      ARGS+=(--corpus /work/corpus); i=$((i+2));;
    --index)
      f="${argv[$i]}"; abs="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")"
      MOUNTS+=(-v "$abs":/work/index.csv:ro)
      ARGS+=(--index /work/index.csv); i=$((i+2));;
    *) ARGS+=("$a"); i=$((i+1));;
  esac
done

# No arguments -> default to the reviewed input slice help banner.
[ ${#ARGS[@]} -eq 0 ] && ARGS=(--scope)

exec docker run "${HARDEN[@]}" "${MOUNTS[@]}" "$IMAGE" "${ARGS[@]}"
