#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build tmp
python3 -B src/clock.py >build/clock.log
python3 -B src/facts.py >build/data.log
clang++ -std=c++20 -fno-fast-math -Wall -O2 -Ibuild -Isrc -Wno-unused-function -framework CoreGraphics -framework CoreText -framework CoreFoundation $(pkg-config --cflags cairo libavformat libavcodec libswscale libavutil) src/film.cpp -o build/film.next $(pkg-config --libs cairo libavformat libavcodec libswscale libavutil)
mv build/film.next build/film
clang++ -std=c++20 -O2 -Wall -Ibuild -Wno-unused-function src/music.cpp -o build/mix.next
mv build/mix.next build/mix
