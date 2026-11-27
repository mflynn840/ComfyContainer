#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

for bin in docker curl; do
  command -v "$bin" >/dev/null 2>&1 || { echo "Required command not found: $bin" >&2; exit 1; }
done
docker compose version >/dev/null 2>&1 || { echo 'Docker Compose v2 is required.' >&2; exit 1; }

if ! docker info >/dev/null 2>&1; then
  echo 'Docker is not running or this user cannot access the Docker daemon.' >&2
  exit 1
fi

if command -v nvidia-smi >/dev/null 2>&1; then
  if ! docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi >/dev/null 2>&1; then
    echo 'NVIDIA GPU passthrough is unavailable. The GPU profile may not start; use ./run.sh cpu for a smoke test.' >&2
  fi
else
  echo 'nvidia-smi is not installed on the host; use ./run.sh cpu for a UI smoke test.' >&2
fi

mkdir -p models/checkpoints models/loras models/vae input output workflows
chmod +x run.sh

if [ ! -f .env ]; then
  cp .env.example .env
fi

PROFILE="${1:-default}"
case "$PROFILE" in
  default) MANIFEST=models.tsv ;;
  flux) MANIFEST=models-flux.tsv ;;
  all) MANIFEST=models.tsv; echo 'The all profile is not recommended; install optional profiles separately.' ;;
  *) echo "Unknown model profile: $PROFILE (use default or flux)" >&2; exit 2 ;;
esac

echo "Downloading the $PROFILE model profile (existing files are kept)..."
while IFS=$'\t' read -r kind filename url description; do
  [[ -z "${kind:-}" || "$kind" == \#* ]] && continue
  target="models/$kind/$filename"
  mkdir -p "$(dirname "$target")"
  if [ -s "$target" ]; then
    echo "Keeping existing $target"
  else
    echo "$description"
    curl -fL --retry 3 --continue-at - "$url" -o "$target"
  fi
done < "$MANIFEST"

echo 'Building and starting ComfyUI...'
docker compose build
./run.sh start
