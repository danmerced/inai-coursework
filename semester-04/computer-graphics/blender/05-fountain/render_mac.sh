#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
MODE="${1:-final}"
case "$MODE" in still|preview|final) ;; *) echo 'Usage: ./render_mac.sh [still|preview|final]';exit 2;; esac
if [[ -z "${BLENDER:-}" ]]; then
 for app in "/Applications/Blender 4.5 LTS.app" "/Applications/Blender.app" /Applications/Blender*.app; do
  [[ -x "$app/Contents/MacOS/Blender" ]] || continue
  BLENDER="$app/Contents/MacOS/Blender";break
 done
fi
if [[ -z "${BLENDER:-}" || ! -x "$BLENDER" ]]; then
 echo 'Blender not found; set BLENDER to its executable path.';exit 1
fi
if [[ "$MODE" != still ]]; then
 command -v ffmpeg >/dev/null || { echo 'Install FFmpeg: brew install ffmpeg';exit 1; }
fi
if [[ "$MODE" == still ]]; then
 SCENE="Aqua.blend"
elif [[ -f Aqua-baked.blend && -f .liquid-bake-complete ]]; then
 SCENE="Aqua-baked.blend"
else
 SCENE="Aqua-bake-ready.blend"
fi
mkdir -p "renders/$MODE"
export AQUA_MODE="$MODE"
"$BLENDER" -b "$SCENE" --python-exit-code 1 --python render_scene.py
if [[ "$MODE" != still ]]; then
 ffmpeg -hide_banner -y -framerate 30 -start_number 33 -i "renders/$MODE/frame_%04d.png" -i assets/Aqua-water.wav -c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -ar 48000 -t 6 -movflags +faststart "renders/Aqua-$MODE.mp4"
 echo "Saved: renders/Aqua-$MODE.mp4"
else
 echo 'Saved: renders/still/poster.png'
fi
