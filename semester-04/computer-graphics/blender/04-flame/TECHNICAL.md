# 04 — INFERNO · The Fire Within (Flame)

An original dark-fantasy short film: forged sword in volcanic stone,
surrounded by authentic simulated fire and smoke in a ruined sanctuary.

## Files

- `Inferno.blend`: editable hero-frame scene, saved on frame 63, with the
  corresponding Mantaflow cache under `fire_cache/`. Keep this folder next to it.
- `Inferno-bake-ready.blend`: same modeling, materials, lights, camera,
  180-frame animation and original soundtrack, with an unbaked domain.
- `Inferno-preview.mp4`: actual frame-by-frame 576×324 Cycles preview with stereo sound (180 unique rendered images).
- `poster.png`: approved original hero composition.
- `assets/Inferno-score.wav`: original six-second stereo score and fire Foley.
- `render_mac.sh`, `render_scene.py`: high-resolution native bake and render.
- `source/`: procedural scene and audio generation scripts.
- `licenses/`: Noto display font license; the font is packed.

**Important:** the complete simulated cache is several GB and is not bundled.
The archive contains the hero-frame cache only, while the complete 180-frame
simulation was calculated for the bundled video. Use the bake-ready scene to
regenerate all frames locally. This intentionally keeps the archive suitable
for GitHub and avoids committing bulky cache folders.

## Technical details

- Mantaflow GAS domain: 80 maximum base-grid cells, 2x noise detail,
  adaptive domain, turbulent fire, seven animated fire + smoke emitters.
- Basalt stone gas collider. Authentic domain fields drive the volumetric
  flame/density shader. No fire image, video or externally imported volume.
- 105 separate animated ember meshes (some hidden for composition).
- Original sword geometry (blade, guard, bronze hilt, pommel, wrapped leather),
  irregular basalt, ruins and amber/blue lighting with animated fire lights.
- Continuous camera orbit; no on-screen titles. 180 frames, 30 fps, 6.0 seconds.
- Blender 4.3.2 was used to create and check; Mac instructions target Blender 4.5 LTS.

## Mac / Apple Silicon

Install FFmpeg if necessary: `brew install ffmpeg`.
Extract the entire archive and cd into its folder in Terminal. Then:

    ./render_mac.sh still     # uses the included frame-63 cache, no full bake
    ./render_mac.sh preview   # bake all frames then render reduced-resolution
    ./render_mac.sh final     # bake once, render 1440x810, 64 samples

The bake uses CPU; the render automatically prefers the Apple Metal GPU.
The script saves `Inferno-baked.blend` and `fire_cache_full/` for subsequent
renders. Allow several GB of free storage; runtime depends on your hardware.
If a bake was interrupted and `fire_cache_full/` already exists, move that
folder aside before using the script again. Render output is under `renders/`.
The script assembles the original stereo WAV with all 180 rendered images.
The preview and both editable scenes contain no on-screen lettering. The
former title region was re-rendered from the same baked simulation and
composited into the original frames; fire, camera, and audio are unchanged.
The Linux build was used for verification; the Mac script was not run on Apple
hardware.

## Git

Do not commit `fire_cache_full/`, `renders/`, `Inferno-baked.blend`, backups or
temporary cache. Keep the matching small hero cache with `Inferno.blend`.
Source scripts are optional; the blend files and supplied renderer are usable
without additional Python packages. The audio generator requires NumPy/SciPy.
