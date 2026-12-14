#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/plates build/guests
export CLANG_MODULE_CACHE_PATH="$PWD/build/modules"
clang++ -O3 -ffast-math -std=c++17 -fno-math-errno -Wall -I../comparison/pelican/cpp src/cyclorama.cpp -o build/turn
encode(){
  local stem="$1" need="$2" w=3840 h=2160
  ffmpeg -nostdin -v error -y -filter_threads 2 -framerate 24 -video_size "$w"x"$h" -pix_fmt rgb24 -f rawvideo -i pipe:0 -an \
  -vf scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1 \
  -c:v libx264 -crf 13 -threads 3 -preset fast -g 12 -bf 2 -maxrate 95M -bufsize 146M -pix_fmt yuv420p -color_range tv \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -x264-params colorprim=bt709:transfer=bt709:colormatrix=bt709 \
  -movflags +faststart -progress "build/$stem.log" "build/$stem.working.mp4"
  [ "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "build/$stem.working.mp4")" = "$need" ]
  mv "build/$stem.working.mp4" "build/plates/$stem.mp4"
  echo "$stem $need"
}
build/turn 1 3840 0 200 | encode parts 200
