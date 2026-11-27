#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ -f .env ]; then
  set -a; source .env; set +a
fi

compose() {
  if [ "${USE_CPU:-0}" = 1 ]; then
    docker compose -f compose.yaml -f compose.cpu.yaml "$@"
  else
    docker compose "$@"
  fi
}

wait_ready() {
  for _ in $(seq 1 30); do
    if compose ps --format '{{.Health}}' comfyui 2>/dev/null | grep -q healthy; then return 0; fi
    sleep 2
  done
  echo 'ComfyUI did not become healthy. Check: ./run.sh logs' >&2
  return 1
}

case "${1:-start}" in
  start)
    compose up -d
    wait_ready || true
    url="http://localhost:${COMFYUI_PORT:-8188}"
    echo "ComfyUI: $url"
    if [ "${NO_BROWSER:-0}" != 1 ]; then
      if command -v xdg-open >/dev/null 2>&1; then xdg-open "$url" >/dev/null 2>&1 &
      elif command -v open >/dev/null 2>&1; then open "$url" >/dev/null 2>&1 &
      fi
    fi
    ;;
  cpu) USE_CPU=1; compose up -d; wait_ready || true; echo "ComfyUI CPU mode: http://localhost:${COMFYUI_PORT:-8188}" ;;
  logs) compose logs -f comfyui ;;
  status) compose ps ;;
  shell) compose exec comfyui bash ;;
  stop) compose down ;;
  restart) compose restart comfyui ;;
  update) compose build --pull; compose up -d ;;
  rebuild) compose build --no-cache; compose up -d ;;
  models) [ -n "${2:-}" ] || { echo 'Usage: ./run.sh models [default|flux]' >&2; exit 2; }; exec ./install.sh "$2" ;;
  clean-output) find output -mindepth 1 -maxdepth 1 -type f -delete; echo 'Removed generated files from output/.' ;;
  pull) exec ./install.sh ;;
  *) echo "Usage: $0 [start|cpu|logs|status|shell|stop|restart|update|rebuild|models PROFILE|clean-output|pull]" >&2; exit 2 ;;
esac
