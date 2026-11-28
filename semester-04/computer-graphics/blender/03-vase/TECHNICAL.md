# 03 — OBSIDIAN · Tales of Scheherazade

Blender Vase assignment — an original short luxury-product film inspired by
the atmosphere of Scheherazade's tales: black glazed ceramic, gold inlay,
polished stone, amber and cool rim lighting, an ornamental palace alcove.

## Deliverables

- Obsidian.blend — editable and self-contained Blender scene
- poster.png — rendered hero frame
- Obsidian-preview.mp4 — real frame-by-frame preview, 180 distinct render frames at 30 FPS
- assets/Obsidian-score.wav — original six-second stereo composition with synchronized Foley
- render_mac.sh and render_scene.py — produce the higher-resolution film on your Mac
- source/ — generation and verification scripts; font assets; original audio source

## Animation and scene

| Frames | Animation |
| ------ | --------- |
| 1–77 | Spiral formation of the hollow ceramic body through Geometry Nodes |
| 12–108 | Gold trim, rosettes and arabesques grow along the sculpture's surface |
| 1–82 | Glaze develops and reflects the studio lighting |
| 104–151 | Extruded OBSIDIAN title and subtitle appear |
| 151–180 | Final hero composition; continuous camera throughout |

Main vessel: original closed manifold hollow mesh (83,456 vertices), twisted
lathe profile with a real wall thickness and a hollow mouth. Gilded ornaments
are separate 3D curve geometry. Materials, architecture, product camera and
studio lighting are editable. Timeline markers document the important beats.

## Open the project

Extract the archive and open Obsidian.blend. Blender 4.3.2 was used to build
and check the scene; Blender 4.5 LTS is suitable for the Mac workflow. Saved at
frame 165 (hero pose). Use camera view and rendered/material preview as needed.
The original score is also present in the Video Sequencer as an audio strip.

## Render on macOS (Metal)

Install FFmpeg if necessary: `brew install ffmpeg`.
From Terminal, cd into the extracted project directory and run:

    ./render_mac.sh still     # full 1440x810 poster
    ./render_mac.sh preview   # quicker 576x324, true 30 FPS + score
    ./render_mac.sh final     # 1440x810, 64 samples, true 30 FPS + score

Output: renders/Obsidian-final.mp4. The script prefers the Apple Metal GPU;
it falls back to CPU if needed. Animation is rendered to PNGs first, then
FFmpeg combines all frames and the original WAV; no frame interpolation or
artificial duplicate-frame slow motion is used. Source .blend is not modified.
If Blender is in another location, set the BLENDER environment variable.

The bundled preview is a reduced-resolution Cycles render (576x324),
denoised externally and encoded with the original score; it is not the
full-resolution Mac export. The final film can be regenerated from the scene.

## Source and credits

The Blender Python scene generator and procedural soundtrack generator are
included for reproducibility. The audio generator requires NumPy and SciPy.
The .blend, assets and built-in renderer require no additional Python packages.
See CREDITS.md and licenses/ for asset provenance and font licenses.
