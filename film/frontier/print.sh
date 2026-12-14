#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash frontier/build.sh
build/front/song 6.35 >build/front/tune.pcm
test "$(stat -f %z build/front/tune.pcm)" -eq 4320000
file="build/front/printing.mp4"
out="The Pareto frontier.mp4"
build/front/flip 3840 0 1080 | ffmpeg -hide_banner -loglevel error -nostdin -filter_threads 2 -y \
 -f rawvideo -video_size 3840x2160 -pixel_format bgra -framerate 48 -i pipe:0 \
 -f s16le -ar 48000 -ac 2 -i build/front/tune.pcm \
 -map 0:v -map 1:a \
 -vf "scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1" \
 -c:v libx264 -crf 15.75 -threads 5 -preset fast -refs 4 \
 -x264-params colorprim=bt709:transfer=bt709:colormatrix=bt709:aq-mode=3 \
 -color_range tv -color_primaries bt709 -color_trc bt709 -colorspace bt709 -g 120 -keyint_min 12 -bf 3 \
 -c:a aac -b:a 256k -ar 48000 -ac 2 -metadata title="Cost per film vs. blind quality" \
 -metadata artist="Polyglot" -metadata comment="The Pareto frontier. Nine versions of Pelican Express. Each dot averages six films. Original synthesized score." \
 -movflags +faststart -progress build/front/printing.log "$file"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$file")" = 1080
mv "$file" "$out"
shasum -a 256 "$out"
