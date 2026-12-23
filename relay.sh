#!/bin/sh
set -eu
file=/run/stream/destination
[ -s "$file" ] || exit 0
target=$(cat "$file")
case "$target" in
    rtmps://*) ;;
    *) echo "Expected a single RTMPS destination" >&2; exit 1 ;;
esac
# Keep the publishing URL out of diagnostic logs.
exec ffmpeg -nostdin -loglevel quiet -i rtmp://127.0.0.1:1935/live/stream -c copy -f flv "$target"
