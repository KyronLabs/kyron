#!/bin/sh
# Default to the internal catalogue. Public packaging requires an explicit argument.
set -eu
out="$PWD/android/app/src/main/assets/kyron_music"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$out"
cd "$tmp"
fetch() {
  curl -fsSL --max-time 60 --retry 3 --max-filesize 16000000 "https://incompetech.com/music/royalty-free/mp3-royaltyfree/$2.mp3" -o "$1.mp3"
  echo "$3  $1.mp3" | sha256sum -c -
  ffmpeg -nostdin -loglevel error -i "$1.mp3" -af apad -t "$4" -ac 1 -ar 24000 -f s16le "$1.pcm"
  test "$(wc -c < "$1.pcm")" = "$((48000*$4))"
}
case "${1:-preview}" in
  preview|catalogue) ;;
  *) exit 2 ;;
esac
if [ "${1:-preview}" = catalogue ]; then
  for id in 0 2 3; do
    test ! -e "$out/$id.pcm" || { echo "Use a clean checkout" >&2; exit 1; }
  done
else
fetch 2 Carefree 8433b770a630d9b1594fd484442c677907ece899a4d149954cd2e74fd733e311 205
fetch 3 Monkeys%20Spinning%20Monkeys a5bb345c23849ad0786aa0bc5157a9f2d4039660fe00282e55754d475f36dc14 125
fi
curl -fsSL --max-time 60 --retry 3 --max-filesize 2000000 -A 'KyronMusic/1.0 (https://github.com/KyronLabs)' 'https://upload.wikimedia.org/wikipedia/commons/a/a6/AuldLangSyne.ogg' -o vocal.ogg
echo '91e0fe21e4a046bf6c3885b87e317c4b17596b91387ac42cc073e7737ddc6d7d  vocal.ogg' | sha256sum -c -
ffmpeg -nostdin -loglevel error -i vocal.ogg -t 42 -ac 1 -ar 24000 -f s16le 4.pcm
test "$(wc -c < 4.pcm)" = 2016000
if [ "${1:-preview}" = catalogue ]; then
  mv 4.pcm "$out/"
  exit 0
fi
/usr/bin/python3 - <<'PY'
import subprocess as sp,numpy as np
track=np.zeros(45*24000,dtype='float64')
for i,line in enumerate(["I left a light on","Above the corner shop","You waved across the road","The last bus didn’t stop","So we walked home","Through the waking town","And when the sun came up","We took the long way round","The long way round"]):
 line=line.replace('didn’t','did not')
 b=sp.check_output(['ffmpeg','-nostdin','-loglevel','error','-f','lavfi','-i',f"flite=text='{line}':voice=slt",'-ar','24000','-ac','1','-f','s16le','-'])
 v=np.frombuffer(b,dtype='<i2').astype(float)
 ids=np.flatnonzero(np.abs(v)>60);v=v[max(0,ids[0]-160):ids[-1]+480];v=v*15000/max(abs(v))
 for lag,amp in [(0,1),(.25,.17),(.5,.09),(.75,.05)]:
  at=int((i*5+lag+.05)*24000);track[at:at+len(v)]+=amp*v
track.astype('<i2').tofile("0.pcm")
PY
test "$(wc -c < 0.pcm)" = 2160000
mv ./*.pcm "$out/"
