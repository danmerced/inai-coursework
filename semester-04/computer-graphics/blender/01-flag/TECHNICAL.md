# BLACK SAILS — Flag / Computer Graphics

Reconstructed Blender coursework for INAI. The cinematographic scene is based on the approved storm look: torn flag, hand-designed crossed cutlasses with a licensed historical skull drawing, cold light, an animated stormy sea and a camera that rises rapidly from the ship's deck, smoothly dollies to a closer angle, and returns to the hero shot without edits or zoom cuts.

## Technical content
- **Cloth** modifier, pin group (hoist), Wind and Turbulence force fields, self-collision, actual geometric tears and holes. Newly simulated and baked for frames 1–200 with animated gusts up to 1220 and cloth time scale 1.12.
- Animated spectrum **Ocean** modifier, surface-foam attribute, Geometry Nodes crest spray, small 3D rain geometry, timber vessel, mast and deck fittings.
- A continuous animated camera move, with matching incoming and outgoing velocity at the smooth dolly transition, a lightning accent at frame 70, a second gust impact at frame 149, and the approved hero composition at frame 174. Brief cloud flashes timed to the storm sound.
- Rendered sequence: frames 21–200, 30 fps, 6 seconds. The 4:3 composition preserves the approved 1440×1080 art direction.
- The sky uses a graded licensed photograph; other scene components are editable 3D geometry. Image textures and audio are packed into the .blend. Separate soundtrack available for MP4 encoding. See CREDITS.md.

## Render on macOS (Apple Silicon)
Open `BlackSails-Cinematic.blend` in Blender 4.5 LTS or run:

```bash
chmod +x render_mac.sh
./render_mac.sh still
./render_mac.sh preview
./render_mac.sh final
```

Final exports 1440×1080, 30 fps, 64-sample adaptive Cycles with Metal GPU and denoising. Preview exports 720×540, 30 fps; sound is mixed by FFmpeg. Blender and FFmpeg must be installed. Rendering duration varies by Mac and settings. No re-bake required.

Music: Scott Buckley, Three Sheets To The Wind (CC BY 4.0), edited with original storm Foley and time-compressed to six seconds. Not a cover of Pirates of the Caribbean.
