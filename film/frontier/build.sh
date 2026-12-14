#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/front
echo 'constexpr int frames=540, speech[]={0};' >build/front/timeline.h
python3 -B src/facts.py
clang++ -std=c++20 -O2 -Wall -Ibuild/front -Isrc -Ibuild -framework CoreGraphics -framework CoreText -framework CoreFoundation $(pkg-config --cflags cairo libavformat libavcodec libswscale libavutil) frontier/show.cpp -o build/front/flip $(pkg-config --libs cairo libavformat libavcodec libswscale libavutil)
if [ -f frontier/song.cpp ]; then clang++ -std=c++20 -Ibuild/front -Isrc -O2 frontier/song.cpp -o build/front/song; fi

