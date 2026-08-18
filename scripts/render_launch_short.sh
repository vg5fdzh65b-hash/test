#!/bin/zsh

set -euo pipefail

repo_root="${0:A:h:h}"
scene_dir="$repo_root/marketing/shorts"
output_dir="$repo_root/marketing/generated"
output_file="$output_dir/closer-launch-short-en.mp4"

command -v rsvg-convert >/dev/null || {
  echo "Missing rsvg-convert. Install librsvg with: brew install librsvg" >&2
  exit 1
}

command -v ffmpeg >/dev/null || {
  echo "Missing ffmpeg. Install it with: brew install ffmpeg" >&2
  exit 1
}

mkdir -p "$output_dir"
cd "$repo_root"

for number in 01 02 03 04; do
  sed "s|href=\"|href=\"file://$repo_root/|g" "$scene_dir/scene-$number.svg" | rsvg-convert \
    --width 1080 \
    --height 1920 \
    - \
    --output "$output_dir/scene-$number.png"
done

overlay_asset() {
  local scene="$1"
  local asset="$2"
  local width="$3"
  local height="$4"
  local x="$5"
  local y="$6"
  local composite="$output_dir/${scene}-composite.png"

  ffmpeg -y -hide_banner -loglevel warning \
    -i "$output_dir/$scene.png" \
    -i "$asset" \
    -filter_complex "[1:v]scale=${width}:${height}[asset];[0:v][asset]overlay=${x}:${y}" \
    -frames:v 1 \
    -update 1 \
    "$composite"
  mv "$composite" "$output_dir/$scene.png"
}

overlay_asset scene-01 "$repo_root/site/public/brand/closer-icon.png" 300 300 390 310
overlay_asset scene-02 "$repo_root/store/screenshots/en-US/iphone-home.jpg" 518 1226 281 348
overlay_asset scene-03 "$repo_root/store/screenshots/en-US/apple-watch-home.png" 510 650 285 720
overlay_asset scene-04 "$repo_root/site/public/brand/closer-icon.png" 400 400 340 270

ffmpeg -y -hide_banner -loglevel warning \
  -loop 1 -t 4 -i "$output_dir/scene-01.png" \
  -loop 1 -t 6 -i "$output_dir/scene-02.png" \
  -loop 1 -t 5 -i "$output_dir/scene-03.png" \
  -loop 1 -t 5 -i "$output_dir/scene-04.png" \
  -filter_complex \
    "[0:v]fps=30,format=yuv420p[v0];[1:v]fps=30,format=yuv420p[v1];[2:v]fps=30,format=yuv420p[v2];[3:v]fps=30,format=yuv420p[v3];[v0][v1][v2][v3]concat=n=4:v=1:a=0[v]" \
  -map "[v]" \
  -c:v libx264 \
  -pix_fmt yuv420p \
  -movflags +faststart \
  "$output_file"

echo "$output_file"
