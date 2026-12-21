# Mainframe Mastery

COBOL, JCL, and Db2 learning library, interview workshops, and banking capstone — structured so **one GitHub repository** powers:

1. **Public Read-Only Website** (hosted on Vercel, auto-updated from GitHub)
2. **Master Library Metadata & Snippet Engine** (`tools/build_library.py` → `data/*.json`)
3. **Private Desktop Study Hub & Offline Android App** (auto-syncs content + snippets from this library; syncs personal progress privately via Supabase)

## Rebuild Library Metadata & Snippets

Requires only standard Python 3 (zero extra packages):

```bash
python tools/build_library.py
```

Check without writing files:

```bash
python tools/build_library.py --check
```

Generated files in `data/`:
- `data/version.json` — tiny update-check manifest (`libraryVersion`, `contentHash`, counts)
- `data/catalog.json` — Master Table of Contents across tracks, modules, sections, artifacts, topic illustrations, and delta file hashes
- `data/snippets.json` — crisp notification & flashcard Snippet Deck (`pitfall`, `recall`, `code`, `scenario`) with stable deterministic IDs and exact source deep links
- `data/cheatcodes.json` — instant offline lookup for SQLCODEs, z/OS ABENDs, COBOL File Status codes, and JCL rules

## Automatic Updates on GitHub & Vercel

1. Push this repo to GitHub (`main` branch).
2. The GitHub Action in `.github/workflows/build-library.yml` automatically rebuilds `data/*.json` whenever lessons or content files change.
3. Connect the repo to Vercel (static output, no build command required). `vercel.json` preserves `.html` links and serves fresh cache headers + CORS for `data/*.json` and `assets/topics/*`.

## Topic Illustrations

Stored in `assets/topics/` following `assets/topics/STYLE_GUIDE.md`. Any new `<track>-<NN>.png` added there is picked up automatically by `tools/build_library.py`.
