set -eu
cd "$(dirname "$0")"
test "$(id -u)" -ne 0 || { echo "Run as your normal SEED user."; exit 1; }
test -w . || { echo "Extract this project under your home folder as your normal user."; exit 1; }
docker info >/dev/null
export PATH="$HOME/.local/bin:$PATH"
command -v uv >/dev/null || python3 -m pip install --user uv
export SEED_EMULATOR_DIR="$PWD/.seed-emulator"
test -d .seed-emulator/.git || git clone https://github.com/seed-labs/seed-emulator.git .seed-emulator
git -C .seed-emulator checkout --detach c74245099603d3e7fe9bc2cfae15f01611fde3d5
uv python install 3.11
test -x .venv/bin/python || uv venv --python 3.11 .venv
uv pip install --python .venv/bin/python -r requirements.txt -c constraints.txt -e .seed-emulator
.venv/bin/python tests/test_detector.py
test -e shadow-output || .venv/bin/python topology/shadow_route.py
test -s shadow-output/docker-compose.yml
