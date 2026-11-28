# 02 — THE WORLD IS YOURS | VINTAGE ASCENSION

Reconstruction of the INAI Computer Graphics assignment **Colored Animated Text**. This is the reference-approved dark brass title sequence: antique cartographic globe, single embossed diagonal phrase wrapped around its sphere, golden optical rays, moving volumetric atmosphere and a warm sunrise.

## Technical content
- 15 editable **3D Text / FONT objects**. Each has solid extrusion, bevel, an independently keyframed world-space flight path, rotation, scale and a slight overshoot. At rest, each glyph is tangent to the diagonal spherical arc.
- Two weathered bronze/gold PBR materials. The fronts have fine mottling and micro-bump; dark sides reveal real extrusion and cast shadows.
- Genuine custom UV sphere, animated rotation, physical raised continents using subdivision and displacement, decorative engraved relief and PBR map textures based on Natural Earth land and international boundary linework.
- Dark sepia procedural radial backplate, true procedural volumetric clouds/haze, animated sunrise light, physically reflective gold highlights, subtle glow and continuous camera move. No cuts, no flat rendered title overlay.
- Original synthesized stereo score and sound effects, with word arrival and sunrise accents, packed into the scene.
- Frames 1–180, **30 fps / 6 seconds**. Full quality: **1440×1080 (4:3)**, preserving the approved reference composition.

## Open in Blender
Open `TheWorldIsYours.blend` with Blender 4.3+ (4.5 LTS recommended). All textures, the font and the soundtrack are packed. Scene opens on frame 165, the approved hero image. In the TITLE collection each letter remains an editable text object. Its channels are available in the Dope Sheet and Graph Editor. The VSE contains the packed sound strip. Use the timeline to inspect the animation and materials.

## Render on Apple Silicon
With Blender and FFmpeg installed, unzip, open a terminal in this folder and run:

```bash
chmod +x render_mac.sh
./render_mac.sh still
./render_mac.sh preview
./render_mac.sh final
```

Mac renderer automatically attempts Metal, with CPU fallback if no Metal device is available. Final profile: 1440×1080, 30 fps, 64 adaptive Cycles samples, OIDN and motion blur. Preview: 576×432, 30 fps. The PNG sequence is combined with the 48 kHz original stereo soundtrack by FFmpeg. Output: `renders/TheWorldIsYours-final.mp4`.

The included `poster.png` is the actual approved 1008×756 Blender render of frame 165, denoised. The full 180-frame preview was rendered separately at reduced resolution. All relevant source assets, textures, font license, and Python scripts for the procedural atlas and score are included. Globe relief is artistic, not measured elevation data.
