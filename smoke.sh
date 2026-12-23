#!/bin/sh
# Use an isolated Compose project. Never publish to a configured relay.
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'docker compose -p "stream-test-$$" -f "$tmp/compose.yaml" down >/dev/null; rm -rf "$tmp"' EXIT
cp compose.yaml mediamtx.yml relay.sh "$tmp"
mkdir "$tmp/recordings" "$tmp/private"
sed '/./recordings:/recordings/d;s/127.0.0.1:1935:1935/127.0.0.1::1935/;s/127.0.0.1:8888:8888/127.0.0.1::8888/' compose.yaml > "$tmp/compose.yaml"
compose() { docker compose -p "stream-test-$$" -f "$tmp/compose.yaml" "$@"; }
compose up -d
compose exec -T server sh -ec '
ffmpeg -v error -re -f lavfi -i testsrc2=size=320x180:rate=12 -t 10 -c:v libx264 -preset ultrafast -g 12 -f flv rtmp://127.0.0.1:1935/live/stream &
pid=$!
sleep 7
wget -qO- http://127.0.0.1:8888/live/stream/index.m3u8 | grep -q EXTM3U
wait "$pid"
sleep 2
ffprobe -v error -show_entries format=duration /recordings/live/stream/*.mp4
'
