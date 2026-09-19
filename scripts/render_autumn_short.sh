#!/bin/zsh
set -euo pipefail

repo_root="${0:A:h:h}"
scene_dir="$repo_root/marketing/autumn-short"
output_dir="$repo_root/marketing/generated"
output_file="$output_dir/closer-autumn-short-en.mp4"

command -v rsvg-convert >/dev/null || { echo "Missing rsvg-convert" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "Missing ffmpeg" >&2; exit 1; }

mkdir -p "$output_dir"
cd "$repo_root"

for number in 01 02 03; do
  rsvg-convert --width 1080 --height 1920 "$scene_dir/scene-$number.svg" \
    --output "$output_dir/autumn-scene-$number.png"
done

ffmpeg -y -hide_banner -loglevel warning \
  -i "$output_dir/autumn-scene-02.png" -i "$repo_root/store/screenshots/en-US/iphone-home.jpg" \
  -filter_complex "[1:v]scale=536:-1,crop=536:1150:0:7[screen];[0:v][screen]overlay=272:300" \
  -frames:v 1 -update 1 "$output_dir/autumn-scene-02-composed.png"
mv "$output_dir/autumn-scene-02-composed.png" "$output_dir/autumn-scene-02.png"

ffmpeg -y -hide_banner -loglevel warning \
  -loop 1 -t 5 -i "$output_dir/autumn-scene-01.png" \
  -loop 1 -t 6 -i "$output_dir/autumn-scene-02.png" \
  -loop 1 -t 5 -i "$output_dir/autumn-scene-03.png" \
  -filter_complex "[0:v]fps=30,format=yuv420p[v0];[1:v]fps=30,format=yuv420p[v1];[2:v]fps=30,format=yuv420p[v2];[v0][v1][v2]concat=n=3:v=1:a=0[v]" \
  -map "[v]" -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$output_file"

echo "$output_file"
