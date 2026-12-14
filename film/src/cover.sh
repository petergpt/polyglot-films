#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
build/film 3840 -1 1 | ffmpeg -nostdin -v error -y -filter_threads 1 -f rawvideo -pix_fmt bgra -s 3840x2160 -i pipe:0 -vf "scale=2400:1350:flags=lanczos,format=yuvj444p" -frames:v 1 -q:v 2 build/cover.jpg
mv build/cover.jpg cover.jpg

