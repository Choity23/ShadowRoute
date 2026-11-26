set -eu
cd "$(dirname "$0")/shadow-output"
if docker compose version >/dev/null 2>&1; then compose=(docker compose); else compose=(docker-compose); fi
"${compose[@]}" up -d --build
"${compose[@]}" ps
