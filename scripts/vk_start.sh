#!/bin/sh
set -eu
umask 077
if [ "$(id -u)" = 0 ]; then
    install -d -m 700 -o worker -g worker /data
    exec gosu worker /bin/sh /worker/vk_start.sh
fi
if [ ! -s "$HOME/.kyron-vk/bot-id" ]; then
    echo 'Waiting for a private Telegram login from the worker shell.'
    while [ ! -s "$HOME/.kyron-vk/bot-id" ]; do sleep 10; done
    sleep 5
fi
exec python /worker/vk_worker.py
