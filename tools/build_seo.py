#!/usr/bin/env python3
"""Generate SEO assets and inject idempotent metadata across Mainframe Mastery.

Pure Python stdlib. Creates/updates:
  - reference.html  (indexable SQLCODE / ABEND / File Status / JCL / VSAM / CICS guide)
  - sitemap.xml     (canonical URLs for all indexable HTML pages)
  - robots.txt      (crawl allowance + sitemap pointer)
  - <!-- MM-SEO-START --> ... <!-- MM-SEO-END --> block inside every HTML <head>
"""

from __future__ import annotations

import html as html_lib
import json
import os
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
SITE_URL = "https://mainframe-mastery.vercel.app"
SEO_START = "<!-- MM-SEO-START -->"
SEO_END = "<!-- MM-SEO-END -->"
MARKER_RE = re.compile(re.escape(SEO_START) + r".*?" + re.escape(SEO_END) + r"\s*", re.S)


def norm_rel(p: Path) -> str:
    return p.relative_to(ROOT).as_posix()


def rel_prefix(html_path: Path) -> str:
    depth = len(html_path.relative_to(ROOT).parts) - 1
    return "../" * depth if depth > 0 else ""


def clean_ws(text: str) -> str:
    text = html_lib.unescape(text or "")
    text = text.replace("\xa0", " ")
    return re.sub(r"\s+", " ", text).strip()


def trim_meta(text: str, limit: int = 158) -> str:
    t = clean_ws(text)
    if len(t) <= limit:
        return t
    cut = t[:limit]
    sp = cut.rfind(" ")
    if sp > int(limit * 0.6):
        return cut[:sp].rstrip(" ,;:-") + "…"
    return cut.rstrip() + "…"


def esc_attr(text: str) -> str:
    return html_lib.escape(clean_ws(text), quote=True)


def canonical_for(rel_path: str) -> str:
    if rel_path == "index.html":
        return f"{SITE_URL}/"
    return f"{SITE_URL}/{rel_path}"


def build_reference_page(cheatcodes: list[dict[str, Any]]) -> str:
    """Build a fast, searchable, Google-indexable SQLCODE / ABEND / File Status reference page."""
    groups = [
        ("sqlcode", "Db2 SQLCODEs", "Common Db2 for z/OS SQL return codes you hit in batch jobs, production support, and interviews."),
        ("abend", "z/OS System ABENDs", "Core S0Cx, S322, S806, and space ABENDs (SB37/SD37/SE37) with the first diagnostic check for each."),
        ("filestatus", "COBOL File Status Codes", "Two-byte FILE STATUS keys for sequential, indexed, and VSAM operations."),
        ("jcl", "JCL Quick Rules", "Essential DISP, COND, GDG, RDW, STEPLIB, and SPACE rules."),
        ("vsam", "VSAM Quick Reference", "KSDS, IDCAMS, and common VSAM open/recovery essentials."),
        ("cics", "CICS Quick Reference", "BMS maps, pseudo-conversational flows, EIBCALEN, and RESP handling."),
    ]

    sections_html: list[str] = []
    faq_entities: list[dict[str, Any]] = []
    for cat, heading, lead in groups:
        items = [c for c in cheatcodes if c["category"] == cat]
        if not items:
            continue
        cards: list[str] = []
        for c in items:
            code = html_lib.escape(c["code"])
            title = html_lib.escape(c["title"])
            summary = html_lib.escape(c["summary"])
            src = html_lib.escape(c["sourceUrl"])
            cid = html_lib.escape(c["id"])
            kw = esc_attr(c.get("keywords", ""))
            cards.append(
                f'    <article class="card ref-item" id="{cid}" data-cat="{cat}" data-kw="{kw}">\n'
                f'      <div style="display:flex;align-items:center;gap:10px;margin-bottom:8px;">\n'
                f'        <code class="inline" style="font-weight:700;font-size:1rem;">{code}</code>\n'
                f'        <h3 style="margin:0;font-size:1.05rem;">{title}</h3>\n'
                f'      </div>\n'
                f'      <p style="margin-bottom:10px;">{summary}</p>\n'
                f'      <a href="{src}" style="font-size:0.9rem;">Read matching lesson →</a>\n'
                f'    </article>'
            )
            faq_entities.append(
                {
                    "@type": "Question",
                    "name": f"What does {c['code']} ({c['title']}) mean?",
                    "acceptedAnswer": {"@type": "Answer", "text": c["summary"]},
                }
            )
        sections_html.append(
            f'<section id="{cat}" class="reveal visible">\n'
            f'  <span class="section-tag">// {cat.upper()}</span>\n'
            f'  <h2>{html_lib.escape(heading)}</h2>\n'
            f'  <p>{html_lib.escape(lead)}</p>\n'
            f'  <div class="card-grid">\n' + "\n".join(cards) + "\n  </div>\n</section>"
        )

    faq_ld = json.dumps(
        {
            "@context": "https://schema.org",
            "@type": "FAQPage",
            "mainEntity": faq_entities,
        },
        ensure_ascii=False,
    )

    body = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>Mainframe Code Reference — SQLCODEs, ABENDs, File Status, JCL, VSAM &amp; CICS · Mainframe Mastery</title>
<link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&family=Space+Grotesk:wght@400;500;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/styles.css">
<style>
  .ref-controls {{ display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin-top:18px; }}
  .ref-search {{ flex:1; min-width:220px; padding:12px 16px; border-radius:12px; border:1px solid rgba(255,255,255,0.18); background:rgba(255,255,255,0.06); color:#f0e9ff; font-size:0.95rem; outline:none; }}
  .ref-search:focus {{ border-color:#00d4ff; }}
  .ref-chip {{ padding:8px 14px; border-radius:999px; border:1px solid rgba(255,255,255,0.18); background:rgba(255,255,255,0.05); color:#f0e9ff; font-size:0.85rem; cursor:pointer; }}
  .ref-chip.active {{ background:#00d4ff; border-color:#00d4ff; color:#0a0118; font-weight:700; }}
  .ref-item[hidden] {{ display:none; }}
</style>
</head>
<body>
<div class="bg-glow"></div>

<nav class="top-nav">
  <div class="nav-inner">
    <a href="index.html" class="logo">⚡ Mainframe Mastery</a>
    <div class="nav-links">
      <a href="index.html">Home</a>
      <a href="reference.html" class="active">Code Reference</a>
      <a href="modules/module-16-interviews.html">COBOL</a>
      <a href="JCL/index.html">JCL</a>
      <a href="DB2/index.html">Db2</a>
      <a href="VSAM/index.html">VSAM</a>
      <a href="CICS/index.html">CICS</a>
    </div>
  </div>
</nav>

<header class="hero">
  <div class="badge">Quick Lookup · {len(cheatcodes)} Essential Mainframe Codes &amp; Rules</div>
  <h1 class="main-title">SQLCODE, ABEND &amp; File Status Reference</h1>
  <p class="subtitle">Fast, practical explanations for Db2 SQLCODEs, z/OS ABENDs, COBOL File Status codes, JCL rules, VSAM, and CICS — each linked directly to the matching lesson.</p>
  <div class="ref-controls">
    <input id="ref-search" class="ref-search" type="search" placeholder="Search -818, +100, S0C7, S806, 39, DISP, KSDS, EIBCALEN…" aria-label="Search codes" />
    <button class="ref-chip active" data-filter="all" type="button">All</button>
    <button class="ref-chip" data-filter="sqlcode" type="button">SQLCODE</button>
    <button class="ref-chip" data-filter="abend" type="button">ABEND</button>
    <button class="ref-chip" data-filter="filestatus" type="button">File Status</button>
    <button class="ref-chip" data-filter="jcl" type="button">JCL</button>
    <button class="ref-chip" data-filter="vsam" type="button">VSAM</button>
    <button class="ref-chip" data-filter="cics" type="button">CICS</button>
  </div>
</header>

<main>
{chr(10).join(sections_html)}
</main>

<footer>
  <p>Mainframe Mastery · <a href="index.html">Home</a> · <a href="reference.html">Code Reference</a> · <a href="privacy.html">Privacy</a></p>
</footer>

<script type="application/ld+json">{faq_ld}</script>
<script>
(() => {{
  const input = document.getElementById('ref-search');
  const chips = Array.from(document.querySelectorAll('.ref-chip'));
  const items = Array.from(document.querySelectorAll('.ref-item'));
  let cat = 'all';
  function apply() {{
    const q = (input.value || '').trim().toLowerCase();
    for (const el of items) {{
      const matchCat = cat === 'all' || el.dataset.cat === cat;
      const matchQ = !q || (el.dataset.kw || '').includes(q);
      el.hidden = !(matchCat && matchQ);
    }}
  }}
  input.addEventListener('input', apply);
  chips.forEach(ch => ch.addEventListener('click', () => {{
    chips.forEach(x => x.classList.remove('active'));
    ch.classList.add('active');
    cat = ch.dataset.filter;
    apply();
  }}));
}})();
</script>
</body>
</html>
"""
    return body


def extract_page_meta(html_text: str, rel_path: str, module_map: dict[str, dict[str, Any]]) -> tuple[str, str, dict[str, Any] | None]:
    t_match = re.search(r"<title>(.*?)</title>", html_text, re.S | re.I)
    title = clean_ws(t_match.group(1)) if t_match else "Mainframe Mastery"

    mod = module_map.get(rel_path)
    if mod:
        desc = mod.get("subtitle") or f"Learn {mod['title']} in the {mod['track'].upper()} track with worked examples and practical interview preparation."
        label = mod["track"].upper()
        ld: dict[str, Any] = {
            "@context": "https://schema.org",
            "@type": "TechArticle",
            "headline": mod["title"],
            "description": trim_meta(desc, 220),
            "url": canonical_for(rel_path),
            "inLanguage": "en",
            "isPartOf": {"@type": "WebSite", "name": "Mainframe Mastery", "url": f"{SITE_URL}/"},
            "author": {"@type": "Organization", "name": "Mainframe Mastery"},
            "educationalLevel": "Intermediate to Senior",
            "keywords": f"{label}, mainframe, {mod['title']}, interview preparation",
        }
        return title, trim_meta(desc), ld

    if rel_path == "index.html":
        desc = "Free hands-on mainframe study platform: 63+ modules across COBOL, JCL, Db2, VSAM, and CICS with worked labs, SQLCODE/ABEND lookup, and 5 interview workshops (2–12 years)."
        ld = {
            "@context": "https://schema.org",
            "@type": "Course",
            "name": "Mainframe Mastery",
            "description": desc,
            "url": f"{SITE_URL}/",
            "provider": {"@type": "Organization", "name": "Mainframe Mastery", "url": f"{SITE_URL}/"},
            "isAccessibleForFree": True,
            "inLanguage": "en",
            "educationalLevel": "Developer, Maintenance & Production Support (2–12 years)",
        }
        return title, trim_meta(desc), ld

    if rel_path == "reference.html":
        desc = "Searchable quick reference for Db2 SQLCODEs (-818, -911, -904, +100), z/OS ABENDs (S0C7, S0C4, S806, SB37), COBOL File Status codes, JCL, VSAM, and CICS rules."
        return title, trim_meta(desc), None

    if rel_path == "interview-prep/questions.html":
        desc = "Core COBOL and mainframe interview questions with concise model answers covering storage, files, loops, tables, memory, and banking batch reconciliation."
        return title, trim_meta(desc), None

    sub_match = re.search(r'<p class="subtitle">(.*?)</p>', html_text, re.S | re.I)
    if sub_match:
        desc = clean_ws(re.sub(r"<[^>]+>", " ", sub_match.group(1)))
    else:
        desc = f"{title} — Free COBOL, JCL, Db2, VSAM & CICS study material and interview preparation on Mainframe Mastery."
    return title, trim_meta(desc), None


def build_seo_block(
    html_path: Path,
    title: str,
    desc: str,
    ld: dict[str, Any] | None,
    noindex: bool = False,
) -> str:
    rel = norm_rel(html_path)
    prefix = rel_prefix(html_path)
    canonical = canonical_for(rel)
    og_image = f"{SITE_URL}/assets/og-card.png"
    robots = "noindex, follow" if noindex else "index, follow"

    lines = [
        SEO_START,
        f'<meta name="description" content="{esc_attr(desc)}" />',
        f'<meta name="robots" content="{robots}" />',
        f'<link rel="canonical" href="{esc_attr(canonical)}" />',
        f'<link rel="icon" type="image/png" href="{prefix}assets/favicon.png" />',
        f'<link rel="apple-touch-icon" href="{prefix}assets/favicon.png" />',
        '<meta property="og:type" content="website" />',
        '<meta property="og:site_name" content="Mainframe Mastery" />',
        f'<meta property="og:title" content="{esc_attr(title)}" />',
        f'<meta property="og:description" content="{esc_attr(desc)}" />',
        f'<meta property="og:url" content="{esc_attr(canonical)}" />',
        f'<meta property="og:image" content="{og_image}" />',
        '<meta name="twitter:card" content="summary_large_image" />',
        f'<meta name="twitter:title" content="{esc_attr(title)}" />',
        f'<meta name="twitter:description" content="{esc_attr(desc)}" />',
        f'<meta name="twitter:image" content="{og_image}" />',
    ]
    if ld:
        lines.append(f'<script type="application/ld+json">{json.dumps(ld, ensure_ascii=False)}</script>')
    lines.append(
        "<script>window.va = window.va || function () { (window.vaq = window.vaq || []).push(arguments); };</script>"
    )
    lines.append('<script defer src="/_vercel/insights/script.js"></script>')
    lines.append(SEO_END)
    return "\n".join(lines)


def inject_head(html_text: str, block: str) -> str:
    cleaned = MARKER_RE.sub("", html_text)
    head_close = re.search(r"</head>", cleaned, re.I)
    if not head_close:
        return html_text
    idx = head_close.start()
    return cleaned[:idx] + block + "\n" + cleaned[idx:]


def main() -> int:
    catalog = json.loads((ROOT / "data" / "catalog.json").read_text(encoding="utf-8"))
    cheatcodes = json.loads((ROOT / "data" / "cheatcodes.json").read_text(encoding="utf-8"))["entries"]
    module_map = {m["url"]: m for m in catalog["modules"] if m.get("url")}

    # 1. Regenerate reference.html cleanly
    ref_path = ROOT / "reference.html"
    ref_path.write_text(build_reference_page(cheatcodes), encoding="utf-8", newline="\n")

    # 2. Inject idempotent SEO block into every HTML file in repo
    html_files = sorted(
        p for p in ROOT.rglob("*.html")
        if ".git" not in p.parts and "node_modules" not in p.parts
    )
    sitemap_entries: list[tuple[str, str, str]] = []
    updated = 0
    for p in html_files:
        rel = norm_rel(p)
        raw = p.read_text(encoding="utf-8", errors="replace")
        noindex = rel in ("404.html", "guide.html")
        title, desc, ld = extract_page_meta(raw, rel, module_map)
        block = build_seo_block(p, title, desc, ld, noindex=noindex)
        new_text = inject_head(raw, block)
        if new_text != raw:
            p.write_text(new_text, encoding="utf-8", newline="\n")
            updated += 1

        if not noindex:
            lastmod = datetime.fromtimestamp(p.stat().st_mtime, tz=timezone.utc).strftime("%Y-%m-%d")
            if rel == "index.html":
                prio = "1.0"
            elif rel in ("reference.html", "JCL/index.html", "DB2/index.html", "VSAM/index.html", "CICS/index.html", "interview-prep/questions.html") or "interviews" in rel:
                prio = "0.9"
            elif rel == "privacy.html":
                prio = "0.3"
            else:
                prio = "0.8"
            sitemap_entries.append((canonical_for(rel), lastmod, prio))

    # 3. Write sitemap.xml
    sm_lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ]
    for loc, lastmod, prio in sitemap_entries:
        sm_lines.append("  <url>")
        sm_lines.append(f"    <loc>{html_lib.escape(loc)}</loc>")
        sm_lines.append(f"    <lastmod>{lastmod}</lastmod>")
        sm_lines.append(f"    <priority>{prio}</priority>")
        sm_lines.append("  </url>")
    sm_lines.append("</urlset>")
    (ROOT / "sitemap.xml").write_text("\n".join(sm_lines) + "\n", encoding="utf-8", newline="\n")

    # 4. Write robots.txt
    robots_txt = f"User-agent: *\nAllow: /\n\nSitemap: {SITE_URL}/sitemap.xml\n"
    (ROOT / "robots.txt").write_text(robots_txt, encoding="utf-8", newline="\n")

    print(f"SEO build complete: {len(html_files)} HTML pages processed ({updated} updated), {len(sitemap_entries)} URLs in sitemap.xml")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
