# 05 — AQUA · Aureole

A non-round architectural fountain inspired by a monumental golden ring in
a luxury atrium. Twenty-one thin, independently simulated strands descend
from the upper inner arch into the curved lower return. The raised reflecting
basin is rectangular with curved corners. The film has no on-screen titles.

## Deliverables

- `Aqua-preview.mp4`: full six-second 30 FPS preview (180 individually rendered
  frames, 576×324) with original stereo water Foley and architectural echo.
- `Aqua.blend`: editable native scene saved at frame 55. A matching native
  sample cache is included in `liquid_cache/`; keep it next to the blend file.
- `Aqua-bake-ready.blend`: complete editable scene ready to bake all frames.
- `poster.png`: higher-resolution actual Cycles render.
- `assets/Aqua-water.wav`: original stereo 48 kHz water ambience.
- `render_mac.sh`, `render_scene.py`: automated full simulation and render.
- `source/`: procedural modeling, lighting revision, audio and cache audit.

## Physics

21 separate native Mantaflow liquid inflows, gravity, watertight ring collider
and curved recirculation outflow. FLIP, grid resolution 128, 3x surface mesh.
212 calculated simulation frames: 1–32 establish continuous water, 33–212
make the 180-frame film. Each video frame used its corresponding native mesh,
not an interpolation or animated tubes. The basin waterline is a separate
procedural Geometry Nodes ripple surface, not a second Mantaflow domain.
Physically refractive IOR 1.333 water, brushed metal, granite, marble, warm
architectural lighting and a continuous dolly/orbit camera.

The full cache was calculated to render the video. The ZIP contains a
hero-frame cache only to keep Git size manageable. Re-bake the complete scene
in Blender to play the native simulation. Rendered using Blender 4.3.2 on Linux;
target Blender 4.5 LTS on Apple Silicon. No external textures or music.

## Mac

Unzip everything, enter the extracted folder, and install FFmpeg if needed
(`brew install ffmpeg`). Then run:

    ./render_mac.sh still     # sample frame 55, matching cache included
    ./render_mac.sh preview   # full CPU bake + 576x324 preview
    ./render_mac.sh final     # full CPU bake + 1440x810 Cycles, 64 samples

Rendering attempts Metal and falls back to CPU. The helper retains the
`Aqua-baked.blend` and `liquid_cache_full/` to reuse the native bake.
Allow several GB of storage. If interrupted during the bake, move the
incomplete cache folder aside before retrying. Mac hardware not tested here.

## Git

The supplied .gitignore excludes large generated caches and render sequences.
Commit the preview, editable scenes, sample cache and source scripts.

## Статус

Рабочая версия с готовым видео и исходной симуляцией. Визуальное качество воды отмечено для дополнительной доработки.
