#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash src/build.sh
count=$(cat build/count)
build/mix full 1.24 > build/mix.raw
test "$(stat -f %z build/mix.raw)" -eq "$((count*8000))"
out="Twenty-Five Ways.mp4" stage=build/printing.mp4 log=build/print.log
w=3840 preset=slow binary=build/film
# Analyse a deterministic all-UHD pass, then spend more bits on the busiest shots.
# Avoid a second proxy of the master for the final picture and sound reviews.
target=$((492000000*8*24/count-274000))
if [ "${1:-}" = "--study" ]; then
  w=960 preset=veryfast out=build/study.mp4 stage=build/sketch.mp4 log=build/study.log
  cp build/film build/study
  binary=build/study
elif [ -n "${1:-}" ]; then out="$1"; fi
input=(-hide_banner -loglevel error -nostdin -filter_threads 2 -y -f rawvideo -video_size "$w"x"$((w*9/16))" -pixel_format bgra -framerate 24 -i pipe:0)
picture=(-vf "scale=out_color_matrix=bt709:in_range=pc:out_range=tv:flags=accurate_rnd+full_chroma_inp+full_chroma_int+bicubic,format=yuv420p,setsar=1"
  -c:v libx264 -pix_fmt yuv420p -threads 5 -preset "$preset" -refs 4
  -x264-params colorprim=bt709:transfer=bt709:colormatrix=bt709:aq-mode=3
  -color_range tv -color_primaries bt709 -color_trc bt709 -colorspace bt709 -g 48 -keyint_min 12 -bf 3)
if [ "$w" -eq 3840 ]; then
  picture+=(-b:v "$target" -maxrate "$((target*3))" -bufsize "$((target*5))" -passlogfile build/rate)
  "$binary" "$w" 0 "$count" | ffmpeg "${input[@]}" "${picture[@]}" -pass 1 -an -progress build/analysis.log -f null /dev/null
  picture+=(-pass 2)
else
  picture+=(-crf 17 -maxrate 6M -bufsize 12M)
fi
"$binary" "$w" 0 "$count" | ffmpeg "${input[@]}" \
  -f s16le -ar 48000 -ac 2 -i build/mix.raw \
  -i 'Twenty-Five Ways.srt' -f ffmetadata -i build/chapters.txt \
  -map 0:v:0 -map 1:a:0 -map 2:s:0 -map_chapters 3 -map_metadata 3 \
  "${picture[@]}" \
  -c:a aac -b:a 256k -ar 48000 -ac 2 -metadata:s:a:0 language=eng \
  -c:s mov_text -metadata:s:s:0 language=eng -metadata:s:s:0 title=English -disposition:s:0 0 \
  -metadata title='Twenty-Five Ways' -metadata artist='Polyglot' \
  -metadata comment='All 25 pelican programs by GPT-6.3 Astra in Codex with Persistent reasoning. AI narration with the Cedar voice.' \
  -movflags +faststart -progress "$log" "$stage"
frames=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$stage")
test "$frames" = "$count"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=color_space,color_transfer,color_primaries -of csv=p=0 "$stage")" = "bt709,bt709,bt709"
test "$(stat -f %z "$stage")" -lt 536870912
python3 -B src/optional.py "$stage"
mv "$stage" "$out"
echo "$out, $frames frames"
