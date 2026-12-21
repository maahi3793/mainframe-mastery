# Topic Illustration Style Guide

Locked visual standard for all **Mainframe Mastery** topic-specific memory anchors inside `assets/topics/`.

## Aesthetic Rules
- **Style:** Minimalist 3D studio icon sculpture in Apple industrial design style — smooth matte porcelain-white ceramic + frosted translucent glass.
- **Background:** Flat, seamless soft alabaster `#F5F6F8` with generous margin and one delicate ambient contact shadow underneath.
- **Lighting:** Soft diffused daylight from top-left. Zero harsh reflections, zero neon glows.
- **Palette (strictly restrained):**
  - Porcelain White (`#FFFFFF` / `#F2F4F7`)
  - Frosted Pale Sky (`#DCEBFA`)
  - Calm Apple Blue (`#0071E3`)
  - Soft Sage Green (`#2E9B6E`) — completion, forward/commit states
  - Warm Muted Amber (`#D97706`) — caution, rollback, revision states
- **Never include:** Dark/black backgrounds, pink/purple neon, text, letters, numbers, or watermarks.
- **Format:** Square `1:1`, optimized WebP/PNG (`512x512`–`640x640`) for fast offline mobile sync.

## Naming Convention
- Track fallbacks: `track-cobol.png`, `track-jcl.png`, `track-db2.png`, `track-vsam.png`, `track-cics.png`
- Per-module visuals: `<track>-<NN>.png` (e.g., `db2-05.png`, `db2-09.png`, `cobol-11.png`, `jcl-09.png`)

`tools/build_library.py` automatically detects every image in `assets/topics/`, wires it to the matching module inside `data/catalog.json` and `data/snippets.json`, and falls back to `track-<track>.png` until a module gets its own unique visual.
