#!/usr/bin/env bash
set -euo pipefail
umask 077

echo "[Latudio] Preparing secure startup..."

mkdir -p /root/.jupyter
mkdir -p /root/ComfyUI/models/checkpoints
mkdir -p /root/ComfyUI/models/loras
mkdir -p /root/ComfyUI/output

python - <<'PY'
import os
import json
from jupyter_server.auth import passwd

password = os.environ.get("LATUDIO_PASSWORD", "")

if len(password.strip()) < 16:
    raise SystemExit(
        "LATUDIO_PASSWORD must contain at least 16 characters."
    )

config = {
    "ServerApp": {
        "ip": "::",
        "port": 8888,
        "port_retries": 0,
        "open_browser": False,
        "allow_root": True,
        "allow_remote_access": True,
        "allow_unauthenticated_access": False,
        "disable_check_xsrf": False,
        "root_dir": "/root"
    },
    "IdentityProvider": {
        "token": ""
    },
    "PasswordIdentityProvider": {
        "hashed_password": passwd(password),
        "password_required": True,
        "allow_password_change": False
    }
}

path = "/root/.jupyter/jupyter_server_config.json"

with open(path, "w") as f:
    json.dump(config, f, indent=2)

os.chmod(path, 0o600)
print("[Latudio] Authentication configured.")
PY

unset LATUDIO_PASSWORD

echo "[Latudio] Starting ComfyUI..."

cd /root/ComfyUI

python main.py \
    --listen 127.0.0.1 \
    --port 8188 &

COMFY_PID=$!

echo "[Latudio] Starting JupyterLab..."

jupyter lab \
    --config=/root/.jupyter/jupyter_server_config.json &

JUPYTER_PID=$!

cleanup() {
    kill "$COMFY_PID" "$JUPYTER_PID" 2>/dev/null || true
}

trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

wait -n "$COMFY_PID" "$JUPYTER_PID"
