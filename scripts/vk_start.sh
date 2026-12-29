#!/bin/sh
set -eu
umask 077
if [ "$(id -u)" = 0 ]; then
    install -d -m 700 -o worker -g worker /data
    exec gosu worker /bin/sh /worker/vk_start.sh
fi

# Fail fast with a readable reason instead of looping silently in Render.
missing=""
for key in KYRON_VK_API KYRON_VK_WORKER_TOKEN KYRON_VK_HOST TG_API_ID TG_API_HASH; do
    eval "val=\${$key:-}"
    if [ -z "$val" ]; then missing="$missing $key"; fi
done
if [ -n "${TG_WORKER_SESSION:-}" ]; then session_mode="TG_WORKER_SESSION"; else session_mode="file"; fi
if [ -n "$missing" ]; then
    echo "VK worker misconfigured; missing:$missing" >&2
    exit 1
fi
case "${KYRON_VK_WORKER_TOKEN}" in
    ????????????????????????????????) : ;;
    *) echo "VK worker misconfigured; KYRON_VK_WORKER_TOKEN must be >= 32 chars" >&2; exit 1 ;;
esac
echo "VK worker starting (session=$session_mode, api=$KYRON_VK_API)"

export KYRON_VK_HEALTH_FILE="${KYRON_VK_HEALTH_FILE:-/data/health.jsonl}"

# Verify Telegram authorization before entering the loops. A bad/expired
# StringSession must surface immediately in Render logs, not as silence.
if ! python /worker/vk_worker.py --check; then
    echo "VK worker: Telegram check failed" >&2
    exit 1
fi

# Health server (best-effort) + worker under a small supervisor: if the
# worker dies, restart it with backoff; Render restarts the container too.
python /worker/vk_health.py &
health_pid=$!
trap 'kill "$health_pid" 2>/dev/null || true' EXIT INT TERM

delay=5
while true; do
    if python /worker/vk_worker.py; then
        echo "VK worker exited cleanly"
        break
    fi
    code=$?
    echo "VK worker exited ($code); restarting in ${delay}s"
    sleep "$delay"
    delay=$((delay * 2))
    if [ "$delay" -gt 120 ]; then delay=120; fi
done
