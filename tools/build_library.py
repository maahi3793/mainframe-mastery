#!/usr/bin/env python3
"""Build Mainframe Mastery library metadata from the repository.

Pure Python stdlib (no third-party packages required).
Generates:
  - data/version.json     (tiny update-check manifest for mobile/desktop sync)
  - data/catalog.json     (Master Table of Contents across COBOL, JCL, Db2, planned tracks)
  - data/snippets.json    (notification & quick-recall Snippet Deck)
  - data/cheatcodes.json  (instant offline ABEND / SQLCODE / File Status / JCL lookup)

Idempotent: if the content hash has not changed, existing libraryVersion and builtAt
are preserved to avoid unnecessary git churn.
"""

from __future__ import annotations

import argparse
import hashlib
import html as html_lib
import json
import re
import sys
from datetime import datetime, timezone
from html.parser import HTMLParser
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"
TOPICS_DIR = ROOT / "assets" / "topics"

SCHEMA_VERSION = 1
TEXT_EXTS = {".bms", ".html", ".json", ".md", ".cbl", ".jcl", ".sql", ".cpy", ".sqb", ".css", ".js", ".txt"}


def norm_rel(path: Path) -> str:
    return path.relative_to(ROOT).as_posix()


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_text(text: str) -> str:
    return sha256_bytes(text.encode("utf-8"))


def short_hash(value: str, length: int = 12) -> str:
    return sha256_text(value)[:length]


def clean_ws(text: str) -> str:
    text = html_lib.unescape(text or "")
    text = text.replace("\xa0", " ")
    return re.sub(r"\s+", " ", text).strip()


def trim_sentence(text: str, max_len: int = 175) -> str:
    """Trim cleanly to fit a phone notification banner without breaking words."""
    t = clean_ws(text)
    if len(t) <= max_len:
        return t
    # Prefer ending cleanly at a sentence boundary if one exists past 55% of max_len
    cut = t[:max_len]
    for punct in (". ", "? ", "! ", "; "):
        idx = cut.rfind(punct)
        if idx >= int(max_len * 0.52):
            return cut[: idx + (1 if punct[0] in ".?!" else 0)].strip()
    sp = cut.rfind(" ")
    if sp > 0:
        return cut[:sp].rstrip(" ,;:-") + "…"
    return cut.rstrip() + "…"


def slug_id(raw: str) -> str:
    return re.sub(r"[^a-zA-Z0-9_-]+", "-", raw).strip("-").lower()


def load_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def illustration_for(module_id: str, track: str) -> str | None:
    """Return relative asset path for a topic illustration if present, else track fallback."""
    for ext in ("png", "webp", "jpg"):
        p = TOPICS_DIR / f"{module_id}.{ext}"
        if p.exists():
            return norm_rel(p)
    for ext in ("png", "webp", "jpg"):
        p = TOPICS_DIR / f"track-{track}.{ext}"
        if p.exists():
            return norm_rel(p)
    return None


class LessonHTMLParser(HTMLParser):
    """Lightweight stdlib parser for extracting title, subtitle, sections, callouts, and Q&A."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.title_text = ""
        self.h1_text = ""
        self.subtitle_text = ""
        self.sections: list[dict[str, str]] = []
        self.callouts: list[dict[str, str]] = []
        self.qa_cards: list[dict[str, str]] = []

        self._in_title = False
        self._in_h1 = False
        self._in_subtitle = False
        self._in_section_h2 = False
        self._in_callout = False
        self._callout_level = "info"
        self._callout_depth = 0
        self._callout_buf: list[str] = []
        self._current_section_id = ""
        self._buf: list[str] = []
        self._div_depth = 0
        self._in_interview_section = False
        self._in_card_h4 = False
        self._in_card_p = False
        self._cur_qa_q = ""
        self._cur_qa_a = ""

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        attr_map = {k: (v or "") for k, v in attrs}
        classes = set(attr_map.get("class", "").split())

        if tag in ("br", "span") and (self._in_h1 or self._in_section_h2 or self._in_subtitle):
            self._buf.append(" ")
        if tag == "title":
            self._in_title = True
            self._buf = []
        elif tag == "h1" and not self.h1_text:
            self._in_h1 = True
            self._buf = []
        elif tag == "p" and "subtitle" in classes and not self.subtitle_text:
            self._in_subtitle = True
            self._buf = []
        elif tag == "section":
            sec_id = attr_map.get("id", "")
            self._current_section_id = sec_id
            if sec_id == "interview":
                self._in_interview_section = True
        elif tag == "h2" and self._current_section_id:
            self._in_section_h2 = True
            self._buf = []
        elif tag == "div":
            if self._in_callout:
                self._callout_depth += 1
            elif "callout" in classes:
                self._in_callout = True
                self._callout_depth = 1
                self._callout_level = "warn" if ("warn" in classes or "danger" in classes or "pitfall" in classes) else "info"
                self._callout_buf = []
        elif tag == "h4" and self._in_interview_section:
            self._in_card_h4 = True
            self._buf = []
        elif tag == "p" and self._in_interview_section and self._cur_qa_q and not self._cur_qa_a:
            self._in_card_p = True
            self._buf = []

    def handle_endtag(self, tag: str) -> None:
        if tag == "title" and self._in_title:
            self.title_text = clean_ws("".join(self._buf))
            self._in_title = False
        elif tag == "h1" and self._in_h1:
            self.h1_text = clean_ws("".join(self._buf))
            self._in_h1 = False
        elif tag == "p" and self._in_subtitle:
            self.subtitle_text = clean_ws("".join(self._buf))
            self._in_subtitle = False
        elif tag == "h2" and self._in_section_h2:
            heading = clean_ws("".join(self._buf))
            if self._current_section_id and heading:
                self.sections.append({"id": self._current_section_id, "title": heading})
            self._in_section_h2 = False
        elif tag == "div" and self._in_callout:
            self._callout_depth -= 1
            if self._callout_depth <= 0:
                txt = clean_ws("".join(self._callout_buf))
                if txt:
                    self.callouts.append(
                        {"sectionId": self._current_section_id, "level": self._callout_level, "text": txt}
                    )
                self._in_callout = False
                self._callout_buf = []
        elif tag == "h4" and self._in_card_h4:
            self._cur_qa_q = clean_ws("".join(self._buf))
            self._in_card_h4 = False
        elif tag == "p" and self._in_card_p:
            self._cur_qa_a = clean_ws("".join(self._buf))
            if self._cur_qa_q and self._cur_qa_a:
                self.qa_cards.append({"q": self._cur_qa_q, "a": self._cur_qa_a})
            self._cur_qa_q = ""
            self._cur_qa_a = ""
            self._in_card_p = False
        elif tag == "section":
            self._in_interview_section = False
            self._current_section_id = ""

    def handle_data(self, data: str) -> None:
        if self._in_title or self._in_h1 or self._in_subtitle or self._in_section_h2 or self._in_card_h4 or self._in_card_p:
            self._buf.append(data)
        if self._in_callout:
            self._callout_buf.append(data)


def parse_html_file(path: Path) -> LessonHTMLParser:
    parser = LessonHTMLParser()
    parser.feed(path.read_text(encoding="utf-8", errors="replace"))
    return parser


def parse_planned_track_modules(track_id: str, dir_name: str) -> list[dict[str, Any]]:
    idx_path = ROOT / dir_name / "index.html"
    if not idx_path.exists():
        return []
    text = idx_path.read_text(encoding="utf-8", errors="replace")
    planned: list[dict[str, Any]] = []
    pattern = re.compile(
        rf'<article class="roadmap-item planned" id="{re.escape(track_id)}-module-(\d+)">\s*'
        r'<span class="module-num">[^<]*</span>\s*'
        r'<h[34]>(.*?)</h[34]>\s*<p>(.*?)</p>',
        re.S,
    )
    for m in pattern.finditer(text):
        num = int(m.group(1))
        title = clean_ws(m.group(2))
        kind = "interview" if "interview" in title.lower() else ("capstone" if "capstone" in title.lower() else "core")
        planned.append(
            {
                "id": f"{track_id}-{num:02d}",
                "track": track_id,
                "number": num,
                "title": title,
                "subtitle": clean_ws(m.group(3)),
                "url": None,
                "kind": kind,
                "status": "planned",
                "sectionCount": 0,
                "sections": [],
                "objectives": [],
                "artifacts": [],
                "illustration": illustration_for(f"{track_id}-{num:02d}", track_id),
                "contentHash": None,
            }
        )
    return planned


def collect_interview_bank_snippets(
    track_id: str,
    dir_name: str,
    label: str,
    mod_num: int,
    html_rel_url: str,
) -> list[dict[str, Any]]:
    """Parse role-based module interview JSONs (developer/maintenance/production-support)."""
    bank_dir = ROOT / dir_name / "content" / f"module{mod_num:02d}"
    if not bank_dir.exists():
        return []
    out: list[dict[str, Any]] = []
    mod_id = f"{track_id}-{mod_num:02d}"
    ill = illustration_for(mod_id, track_id)
    role_map = {
        "developer.json": "developer",
        "maintenance.json": "maintenance",
        "production-support.json": "support",
    }
    for fname, role in role_map.items():
        fpath = bank_dir / fname
        if not fpath.exists():
            continue
        data = load_json(fpath)
        for q in data.get("questions", []):
            qid = q.get("id", "")
            band = q.get("band", "5-8")
            scenario = clean_ws(q.get("scenario", ""))
            ans = clean_ws(" ".join(q.get("answer", [])))
            qtitle = clean_ws(q.get("title", f"{label} Scenario"))
            if scenario and ans:
                out.append(
                    {
                        "id": f"{track_id}-m{mod_num:02d}-{qid}-scenario",
                        "type": "scenario",
                        "track": track_id,
                        "moduleId": mod_id,
                        "role": role,
                        "band": band,
                        "badge": f"{label} · {role.title()}",
                        "title": qtitle,
                        "body": trim_sentence(scenario, 175),
                        "answer": ans,
                        "sourceUrl": f"{html_rel_url}#{qid}",
                        "tags": [track_id, "interview", role, band],
                        "illustration": ill,
                        "sourceHash": short_hash(scenario + "|" + ans),
                    }
                )
    return out


def collect_structured_track(
    track_id: str,
    dir_name: str,
    label: str,
    interview_mod_num: int | None = None,
) -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    """Generic collector for tracks using content/moduleXX/lesson.json + Practice/moduleXX/exercises.json."""
    modules: list[dict[str, Any]] = []
    snippets: list[dict[str, Any]] = []
    mod_dir = ROOT / dir_name / "modules"
    labs_dir = ROOT / dir_name / "labs"
    if not mod_dir.exists():
        return modules, snippets

    for html_path in sorted(mod_dir.glob("module-*.html")):
        m = re.match(r"module-(\d+)-", html_path.name)
        if not m:
            continue
        num = int(m.group(1))
        mod_id = f"{track_id}-{num:02d}"
        rel_url = norm_rel(html_path)
        lesson_json_path = ROOT / dir_name / "content" / f"module{num:02d}" / "lesson.json"
        ex_json_path = ROOT / dir_name / "Practice" / f"module{num:02d}" / "exercises.json"
        ill = illustration_for(mod_id, track_id)
        mod_labs_dir = labs_dir / f"module{num:02d}"
        artifacts = (
            sorted(
                norm_rel(p)
                for p in mod_labs_dir.rglob("*")
                if p.is_file() and p.suffix in {".sql", ".cbl", ".sqb", ".jcl", ".bms", ".cpy", ".txt"}
            )
            if mod_labs_dir.exists()
            else []
        )

        sections: list[dict[str, str]] = []
        objectives: list[str] = []
        title = ""
        subtitle = ""
        hash_parts = [html_path.read_bytes()]

        if lesson_json_path.exists():
            ld = load_json(lesson_json_path)
            hash_parts.append(lesson_json_path.read_bytes())
            title = clean_ws(ld.get("title", ""))
            subtitle = clean_ws(ld.get("subtitle", ""))
            objectives = [clean_ws(o) for o in ld.get("objectives", [])]
            for s in ld.get("sections", []):
                sections.append({"id": s.get("id", ""), "title": clean_ws(s.get("title", ""))})
                for b_idx, block in enumerate(s.get("blocks", []), start=1):
                    if block.get("type") == "callout":
                        txt = clean_ws(block.get("text", ""))
                        ctitle = clean_ws(block.get("title", title))
                        if len(txt) >= 30:
                            snippets.append(
                                {
                                    "id": f"{mod_id}-{slug_id(s.get('id', 'sec'))}-co{b_idx}",
                                    "type": "pitfall",
                                    "track": track_id,
                                    "moduleId": mod_id,
                                    "role": "common",
                                    "band": "2-4" if num <= 2 else ("5-8" if num <= 4 else "9-12"),
                                    "badge": f"{label} M{num:02d} · Key Rule",
                                    "title": ctitle,
                                    "body": trim_sentence(txt, 175),
                                    "answer": txt,
                                    "sourceUrl": f"{rel_url}#{s.get('id', '')}",
                                    "tags": [track_id, f"module-{num:02d}", "rule"],
                                    "illustration": ill,
                                    "sourceHash": short_hash(ctitle + "|" + txt),
                                }
                            )
        else:
            parsed = parse_html_file(html_path)
            title = parsed.h1_text or parsed.title_text.split("·")[0].strip()
            subtitle = parsed.subtitle_text
            sections = parsed.sections

        if ex_json_path.exists():
            hash_parts.append(ex_json_path.read_bytes())
            ex_list = load_json(ex_json_path)
            if isinstance(ex_list, list):
                for ex in ex_list[:6]:
                    eid = ex.get("id", "E")
                    task = clean_ws(ex.get("task", ""))
                    ans = clean_ws(ex.get("self_check", ""))
                    if task and ans:
                        snippets.append(
                            {
                                "id": f"{mod_id}-{eid}-recall",
                                "type": "recall",
                                "track": track_id,
                                "moduleId": mod_id,
                                "role": "common",
                                "band": "2-4" if num <= 2 else ("5-8" if num <= 4 else "9-12"),
                                "badge": f"{label} M{num:02d} · Recall",
                                "title": clean_ws(ex.get("title", title)),
                                "body": trim_sentence(task, 175),
                                "answer": ans,
                                "sourceUrl": f"{rel_url}#practice",
                                "tags": [track_id, f"module-{num:02d}", "recall"],
                                "illustration": ill,
                                "sourceHash": short_hash(task + "|" + ans),
                            }
                        )

        kind = (
            "interview"
            if (interview_mod_num is not None and num == interview_mod_num) or "interview" in title.lower()
            else ("capstone" if "capstone" in title.lower() else "core")
        )
        modules.append(
            {
                "id": mod_id,
                "track": track_id,
                "number": num,
                "title": title,
                "subtitle": subtitle,
                "url": rel_url,
                "kind": kind,
                "status": "available",
                "sectionCount": len(sections),
                "sections": sections,
                "objectives": objectives,
                "artifacts": artifacts,
                "illustration": ill,
                "contentHash": sha256_bytes(b"".join(hash_parts))[:12],
            }
        )

        if interview_mod_num is not None and num == interview_mod_num:
            snippets.extend(collect_interview_bank_snippets(track_id, dir_name, label, num, rel_url))

    modules.extend(parse_planned_track_modules(track_id, dir_name))
    return modules, snippets


def parse_interview_prep_cards() -> list[dict[str, str]]:
    """Extract Q&A cards from interview-prep/questions.html."""
    p = ROOT / "interview-prep" / "questions.html"
    if not p.exists():
        return []
    text = p.read_text(encoding="utf-8", errors="replace")
    out: list[dict[str, str]] = []
    pat = re.compile(
        r'<div class="card"[^>]*>\s*<h4>(Q\d+\.\s*.*?)</h4>\s*<p>(.*?)</p>\s*</div>',
        re.S,
    )
    for m in pat.finditer(text):
        q = clean_ws(re.sub(r"<[^>]+>", " ", m.group(1)))
        a = clean_ws(re.sub(r"<[^>]+>", " ", m.group(2)))
        a = re.sub(r"^A:\s*", "", a)
        if q and a:
            out.append({"q": q, "a": a})
    return out


def collect_cobol_modules() -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    modules: list[dict[str, Any]] = []
    snippets: list[dict[str, Any]] = []
    prog_dir = ROOT / "programs"
    prog_files = sorted(norm_rel(p) for p in prog_dir.rglob("*.cbl")) if prog_dir.exists() else []

    for html_path in sorted((ROOT / "modules").glob("module-*.html")):
        m = re.match(r"module-(\d+)-", html_path.name)
        if not m:
            continue
        num = int(m.group(1))
        mod_id = f"cobol-{num:02d}"
        parsed = parse_html_file(html_path)
        raw_bytes = html_path.read_bytes()
        rel_url = norm_rel(html_path)
        prefix = f"M{num:02d}"
        artifacts = [pf for pf in prog_files if Path(pf).name.upper().startswith(prefix)]
        kind = "interview" if num == 16 else ("capstone" if num == 15 else "core")
        title = parsed.h1_text or re.sub(r"^Module \d+\s*[—-]\s*", "", parsed.title_text.split("·")[0]).strip()
        if num == 16 and "Own the Outcome" in title:
            title = "COBOL Interview Workshop"
        ill = illustration_for(mod_id, "cobol")

        modules.append(
            {
                "id": mod_id,
                "track": "cobol",
                "number": num,
                "title": title,
                "subtitle": parsed.subtitle_text,
                "url": rel_url,
                "kind": kind,
                "status": "available",
                "sectionCount": len(parsed.sections),
                "sections": parsed.sections,
                "objectives": [],
                "artifacts": artifacts,
                "illustration": ill,
                "contentHash": sha256_bytes(raw_bytes)[:12],
            }
        )

        # Pull concise warning/tip callouts into pitfall snippets (skip interview workshop HTML duplication)
        if num != 16:
            c_idx = 0
            for co in parsed.callouts:
                txt = co["text"]
                if len(txt) < 40 or co["level"] != "warn":
                    continue
                c_idx += 1
                if c_idx > 2:
                    break
                sec_id = co["sectionId"]
                source_url = f"{rel_url}#{sec_id}" if sec_id else rel_url
                snip_id = f"{mod_id}-callout-{c_idx}"
                snippets.append(
                    {
                        "id": snip_id,
                        "type": "pitfall",
                        "track": "cobol",
                        "moduleId": mod_id,
                        "role": "common",
                        "band": "2-4" if num <= 6 else ("5-8" if num <= 12 else "9-12"),
                        "badge": f"COBOL M{num:02d} · Watch Out",
                        "title": title,
                        "body": trim_sentence(txt, 175),
                        "answer": txt,
                        "sourceUrl": source_url,
                        "tags": ["cobol", f"module-{num:02d}", "pitfall"],
                        "illustration": ill,
                        "sourceHash": short_hash(txt),
                    }
                )

    # Structured Module 16 Interview Bank (108 questions -> crisp pitfalls + scenarios + quick recalls)
    m16_json = ROOT / "Practice" / "module16" / "interview-data.json"
    if m16_json.exists():
        data = load_json(m16_json)
        ill16 = illustration_for("cobol-16", "cobol")
        for q in data.get("questions", []):
            qid = q["id"]
            role = q.get("role", "common")
            band = q.get("band", "5-8")
            topic = q.get("topic", "COBOL")
            prompt = clean_ws(q.get("prompt", ""))
            ans = clean_ws(" ".join(q.get("answer", [])))
            pitfall = clean_ws(q.get("pitfall", ""))
            source_url = f"modules/module-16-interviews.html#{qid}"
            tags = ["cobol", "interview", role, band, slug_id(topic)]

            # 1) Scenario / Interview Question card
            if prompt and ans:
                snippets.append(
                    {
                        "id": f"cobol-m16-{qid}-scenario",
                        "type": "scenario",
                        "track": "cobol",
                        "moduleId": "cobol-16",
                        "role": role,
                        "band": band,
                        "badge": f"COBOL · {topic}",
                        "title": clean_ws(q.get("title", topic)),
                        "body": trim_sentence(prompt, 175),
                        "answer": ans,
                        "sourceUrl": source_url,
                        "tags": tags,
                        "illustration": ill16,
                        "sourceHash": short_hash(prompt + "|" + ans),
                    }
                )

            # 2) Sharp Pitfall card (great for morning lock-screen nudges!)
            if pitfall:
                snippets.append(
                    {
                        "id": f"cobol-m16-{qid}-pitfall",
                        "type": "pitfall",
                        "track": "cobol",
                        "moduleId": "cobol-16",
                        "role": role,
                        "band": band,
                        "badge": f"COBOL Trap · {topic}",
                        "title": clean_ws(q.get("title", topic)),
                        "body": trim_sentence(pitfall, 175),
                        "answer": ans,
                        "sourceUrl": source_url,
                        "tags": tags + ["pitfall"],
                        "illustration": ill16,
                        "sourceHash": short_hash(pitfall + "|" + ans),
                    }
                )

    # Central interview-prep bank (Q1-Q16)
    for idx, qa in enumerate(parse_interview_prep_cards(), start=1):
        q_title = re.sub(r"^Q\d+\.\s*", "", qa["q"])
        snippets.append(
            {
                "id": f"cobol-prep-Q{idx:02d}",
                "type": "recall",
                "track": "cobol",
                "moduleId": "cobol-15",
                "role": "common",
                "band": "5-8",
                "badge": "COBOL · Quick Recall",
                "title": trim_sentence(q_title, 72),
                "body": trim_sentence(q_title, 165),
                "answer": qa["a"],
                "sourceUrl": "interview-prep/questions.html",
                "tags": ["cobol", "interview-prep", "recall"],
                "illustration": illustration_for("cobol-15", "cobol"),
                "sourceHash": short_hash(qa["q"] + "|" + qa["a"]),
            }
        )

    return modules, snippets


def collect_jcl_modules() -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    modules: list[dict[str, Any]] = []
    snippets: list[dict[str, Any]] = []
    jobs_dir = ROOT / "JCL" / "jobs"
    job_files = sorted(norm_rel(p) for p in jobs_dir.rglob("*.jcl")) if jobs_dir.exists() else []

    for html_path in sorted((ROOT / "JCL" / "modules").glob("module-*.html")):
        m = re.match(r"module-(\d+)-", html_path.name)
        if not m:
            continue
        num = int(m.group(1))
        mod_id = f"jcl-{num:02d}"
        rel_url = norm_rel(html_path)
        lesson_json_path = ROOT / "JCL" / "content" / f"module{num:02d}" / "lesson.json"
        ex_json_path = ROOT / "JCL" / "Practice" / f"module{num:02d}" / "exercises.json"
        kind = "interview" if num == 18 else ("capstone" if num == 17 else "core")
        ill = illustration_for(mod_id, "jcl")
        artifacts = [jf for jf in job_files if f"/module{num:02d}/" in jf or Path(jf).name.upper().startswith(f"J{num:02d}")]

        sections: list[dict[str, str]] = []
        objectives: list[str] = []
        title = ""
        subtitle = ""
        hash_parts = [html_path.read_bytes()]

        if lesson_json_path.exists():
            ld = load_json(lesson_json_path)
            hash_parts.append(lesson_json_path.read_bytes())
            title = clean_ws(ld.get("title", ""))
            subtitle = clean_ws(ld.get("subtitle", ""))
            objectives = [clean_ws(o) for o in ld.get("objectives", [])]
            for s in ld.get("sections", []):
                sections.append({"id": s.get("id", ""), "title": clean_ws(s.get("title", ""))})
                # Extract callouts for crisp snippets
                for b_idx, block in enumerate(s.get("blocks", []), start=1):
                    if block.get("type") == "callout" and block.get("level") in ("warn", "danger", "caution", "tip"):
                        txt = clean_ws(block.get("text", ""))
                        ctitle = clean_ws(block.get("title", title))
                        if len(txt) >= 30:
                            snippets.append(
                                {
                                    "id": f"{mod_id}-{slug_id(s.get('id', 'sec'))}-co{b_idx}",
                                    "type": "pitfall",
                                    "track": "jcl",
                                    "moduleId": mod_id,
                                    "role": "common",
                                    "band": "2-4" if num <= 7 else ("5-8" if num <= 14 else "9-12"),
                                    "badge": f"JCL M{num:02d} · Key Rule",
                                    "title": ctitle,
                                    "body": trim_sentence(txt, 175),
                                    "answer": txt,
                                    "sourceUrl": f"{rel_url}#{s.get('id', '')}",
                                    "tags": ["jcl", f"module-{num:02d}", "rule"],
                                    "illustration": ill,
                                    "sourceHash": short_hash(ctitle + "|" + txt),
                                }
                            )
        else:
            parsed = parse_html_file(html_path)
            title = parsed.h1_text or re.sub(r"^Module \d+\s*[—-]\s*", "", parsed.title_text.split("·")[0]).strip()
        if num == 16 and "Own the Outcome" in title:
            title = "COBOL Interview Workshop"
            subtitle = parsed.subtitle_text
            sections = parsed.sections

        # Extract JCL practice exercises -> crisp quick-recall cards (limit 3 high-signal per module to stay balanced)
        if ex_json_path.exists():
            hash_parts.append(ex_json_path.read_bytes())
            ex_list = load_json(ex_json_path)
            if isinstance(ex_list, list):
                for ex in ex_list[:4]:
                    eid = ex.get("id", "E")
                    task = clean_ws(ex.get("task", ""))
                    ans = clean_ws(ex.get("self_check", ""))
                    if task and ans:
                        snippets.append(
                            {
                                "id": f"{mod_id}-{eid}-recall",
                                "type": "recall",
                                "track": "jcl",
                                "moduleId": mod_id,
                                "role": "common",
                                "band": "2-4" if num <= 7 else ("5-8" if num <= 14 else "9-12"),
                                "badge": f"JCL M{num:02d} · Recall",
                                "title": clean_ws(ex.get("title", title)),
                                "body": trim_sentence(task, 175),
                                "answer": ans,
                                "sourceUrl": f"{rel_url}#practice",
                                "tags": ["jcl", f"module-{num:02d}", "recall"],
                                "illustration": ill,
                                "sourceHash": short_hash(task + "|" + ans),
                            }
                        )

        modules.append(
            {
                "id": mod_id,
                "track": "jcl",
                "number": num,
                "title": title,
                "subtitle": subtitle,
                "url": rel_url,
                "kind": kind,
                "status": "available",
                "sectionCount": len(sections),
                "sections": sections,
                "objectives": objectives,
                "artifacts": artifacts,
                "illustration": ill,
                "contentHash": sha256_bytes(b"".join(hash_parts))[:12],
            }
        )

    # JCL Module 18 structured interview banks
    m18_dir = ROOT / "JCL" / "content" / "module18"
    if m18_dir.exists():
        ill18 = illustration_for("jcl-18", "jcl")
        role_map = {"developer.json": "developer", "maintenance.json": "maintenance", "production-support.json": "support"}
        for fname, role in role_map.items():
            fpath = m18_dir / fname
            if not fpath.exists():
                continue
            data = load_json(fpath)
            for q in data.get("questions", []):
                qid = q.get("id", "")
                band = q.get("band", "5-8")
                scenario = clean_ws(q.get("scenario", ""))
                ans = clean_ws(" ".join(q.get("answer", [])))
                qtitle = clean_ws(q.get("title", "JCL Scenario"))
                if scenario and ans:
                    snippets.append(
                        {
                            "id": f"jcl-m18-{qid}-scenario",
                            "type": "scenario",
                            "track": "jcl",
                            "moduleId": "jcl-18",
                            "role": role,
                            "band": band,
                            "badge": f"JCL · {role.title()}",
                            "title": qtitle,
                            "body": trim_sentence(scenario, 175),
                            "answer": ans,
                            "sourceUrl": f"JCL/modules/module-18-interviews.html#{qid}",
                            "tags": ["jcl", "interview", role, band],
                            "illustration": ill18,
                            "sourceHash": short_hash(scenario + "|" + ans),
                        }
                    )

    return modules, snippets


def collect_db2_modules() -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    modules: list[dict[str, Any]] = []
    snippets: list[dict[str, Any]] = []
    labs_dir = ROOT / "DB2" / "labs"

    for html_path in sorted((ROOT / "DB2" / "modules").glob("module-*.html")):
        m = re.match(r"module-(\d+)-", html_path.name)
        if not m:
            continue
        num = int(m.group(1))
        mod_id = f"db2-{num:02d}"
        rel_url = norm_rel(html_path)
        lesson_json_path = ROOT / "DB2" / "content" / f"module{num:02d}" / "lesson.json"
        ex_json_path = ROOT / "DB2" / "Practice" / f"module{num:02d}" / "exercises.json"
        ill = illustration_for(mod_id, "db2")
        mod_labs_dir = labs_dir / f"module{num:02d}"
        artifacts = (
            sorted(norm_rel(p) for p in mod_labs_dir.rglob("*") if p.is_file() and p.suffix in {".sql", ".cbl", ".sqb", ".jcl"})
            if mod_labs_dir.exists()
            else []
        )

        sections: list[dict[str, str]] = []
        objectives: list[str] = []
        title = ""
        subtitle = ""
        hash_parts = [html_path.read_bytes()]

        if lesson_json_path.exists():
            ld = load_json(lesson_json_path)
            hash_parts.append(lesson_json_path.read_bytes())
            title = clean_ws(ld.get("title", ""))
            subtitle = clean_ws(ld.get("subtitle", ""))
            objectives = [clean_ws(o) for o in ld.get("objectives", [])]
            for s in ld.get("sections", []):
                sections.append({"id": s.get("id", ""), "title": clean_ws(s.get("title", ""))})
                for b_idx, block in enumerate(s.get("blocks", []), start=1):
                    if block.get("type") == "callout":
                        txt = clean_ws(block.get("text", ""))
                        ctitle = clean_ws(block.get("title", title))
                        if len(txt) >= 30:
                            snippets.append(
                                {
                                    "id": f"{mod_id}-{slug_id(s.get('id', 'sec'))}-co{b_idx}",
                                    "type": "pitfall",
                                    "track": "db2",
                                    "moduleId": mod_id,
                                    "role": "common",
                                    "band": "2-4" if num <= 4 else ("5-8" if num <= 7 else "9-12"),
                                    "badge": f"Db2 M{num:02d} · Key Rule",
                                    "title": ctitle,
                                    "body": trim_sentence(txt, 175),
                                    "answer": txt,
                                    "sourceUrl": f"{rel_url}#{s.get('id', '')}",
                                    "tags": ["db2", f"module-{num:02d}", "rule"],
                                    "illustration": ill,
                                    "sourceHash": short_hash(ctitle + "|" + txt),
                                }
                            )
        else:
            parsed = parse_html_file(html_path)
            title = parsed.h1_text or parsed.title_text.split("·")[0].strip()
            subtitle = parsed.subtitle_text
            sections = parsed.sections

        if ex_json_path.exists():
            hash_parts.append(ex_json_path.read_bytes())
            ex_list = load_json(ex_json_path)
            if isinstance(ex_list, list):
                for ex in ex_list[:6]:
                    eid = ex.get("id", "E")
                    task = clean_ws(ex.get("task", ""))
                    ans = clean_ws(ex.get("self_check", ""))
                    if task and ans:
                        snippets.append(
                            {
                                "id": f"{mod_id}-{eid}-recall",
                                "type": "recall",
                                "track": "db2",
                                "moduleId": mod_id,
                                "role": "common",
                                "band": "2-4" if num <= 4 else ("5-8" if num <= 7 else "9-12"),
                                "badge": f"Db2 M{num:02d} · Recall",
                                "title": clean_ws(ex.get("title", title)),
                                "body": trim_sentence(task, 175),
                                "answer": ans,
                                "sourceUrl": f"{rel_url}#practice",
                                "tags": ["db2", f"module-{num:02d}", "recall"],
                                "illustration": ill,
                                "sourceHash": short_hash(task + "|" + ans),
                            }
                        )

        modules.append(
            {
                "id": mod_id,
                "track": "db2",
                "number": num,
                "title": title,
                "subtitle": subtitle,
                "url": rel_url,
                "kind": "core",
                "status": "available",
                "sectionCount": len(sections),
                "sections": sections,
                "objectives": objectives,
                "artifacts": artifacts,
                "illustration": ill,
                "contentHash": sha256_bytes(b"".join(hash_parts))[:12],
            }
        )

    # Append planned Db2 Modules if any + Module 18 interview workshop snippets
    m18_html = next((m["url"] for m in modules if m["id"] == "db2-18" and m["url"]), None)
    if m18_html:
        snippets.extend(collect_interview_bank_snippets("db2", "DB2", "Db2", 18, m18_html))
    modules.extend(parse_planned_track_modules("db2", "DB2"))
    return modules, snippets


def build_cheatcodes() -> list[dict[str, Any]]:
    """Curated, factual mainframe cheat codes cross-linked directly into this course."""
    entries = [
        # Db2 SQLCODEs
        ("sql-0", "sqlcode", "0", "SQL Success", "Statement succeeded cleanly (still inspect SQLWARN0 for warnings before trusting data).", "db2", "DB2/modules/module-09-cursors.html#one-fetch"),
        ("sql-p100", "sqlcode", "+100", "Row Not Found / End of Data", "No row matched, or forward cursor reached end of result set. Stop consuming host variables and close cursor.", "db2", "DB2/modules/module-09-cursors.html#one-fetch"),
        ("sql-m180", "sqlcode", "-180", "Invalid Date/Time/Timestamp Format", "Host string does not match valid Db2 date, time, or timestamp syntax.", "db2", "DB2/modules/module-02-select.html"),
        ("sql-m204", "sqlcode", "-204", "Undefined Object Name", "Table, view, or alias does not exist under the qualified schema/owner.", "db2", "DB2/modules/module-01-intro.html"),
        ("sql-m206", "sqlcode", "-206", "Invalid Column Reference", "Referenced column name is missing from the FROM tables or host query.", "db2", "DB2/modules/module-02-select.html"),
        ("sql-m305", "sqlcode", "-305", "NULL Value With No Indicator", "A nullable column returned NULL but FETCH/SELECT INTO omitted the halfword indicator (PIC S9(4) COMP-5).", "db2", "DB2/modules/module-07-embedded-sql.html"),
        ("sql-m501", "sqlcode", "-501", "Cursor Not Open", "FETCH or CLOSE issued on a cursor that is not currently OPEN (or closed after COMMIT without WITH HOLD).", "db2", "DB2/modules/module-09-cursors.html"),
        ("sql-m502", "sqlcode", "-502", "Cursor Already Open", "OPEN issued on a cursor that is already open. CLOSE it before reopening with new host parameters.", "db2", "DB2/modules/module-09-cursors.html#open-and-bind"),
        ("sql-m551", "sqlcode", "-551", "Authorization Failure", "Execution ID lacks required privilege (SELECT, INSERT, EXECUTE, etc.) on the target object.", "db2", "DB2/modules/module-01-intro.html"),
        ("sql-m803", "sqlcode", "-803", "Duplicate Key Violation", "INSERT or UPDATE would violate a unique index or primary key constraint.", "db2", "DB2/modules/module-10-sqlcode.html"),
        ("sql-m805", "sqlcode", "-805", "DBRM / Package Not Found", "Package collection, name, version, or consistency token was not found in the plan's package list.", "db2", "DB2/modules/module-08-compile-bind-run.html"),
        ("sql-m811", "sqlcode", "-811", "Multiple Rows Returned", "Singleton SELECT INTO matched more than one row. Verify key uniqueness or switch to a cursor.", "db2", "DB2/modules/module-07-embedded-sql.html"),
        ("sql-m818", "sqlcode", "-818", "Timestamp Mismatch", "Load module precompile timestamp does not match bound DBRM/package timestamp. Check deployment/bind alignment.", "db2", "DB2/modules/module-15-deployment.html"),
        ("sql-m904", "sqlcode", "-904", "Unavailable Resource", "Check reason code, resource type, and resource name (tablespace stopped, work-file space, image copy pending, etc.).", "db2", "DB2/modules/module-10-sqlcode.html"),
        ("sql-m911", "sqlcode", "-911", "Deadlock or Timeout (Rolled Back)", "Unit of work was rolled back automatically (reason 00C90088 deadlock, 00C9008E timeout). Recover/reposition safely.", "db2", "DB2/modules/module-11-locking.html"),
        ("sql-m913", "sqlcode", "-913", "Deadlock or Timeout (No Rollback)", "Statement failed due to deadlock/timeout, and the application must decide whether to ROLLBACK/retry.", "db2", "DB2/modules/module-11-locking.html"),
        ("sql-m922", "sqlcode", "-922", "Authorization / Connection Failure", "Connection to Db2 failed authorization or subsystem/plan access checks.", "db2", "DB2/modules/module-08-compile-bind-run.html"),
        # z/OS ABENDs
        ("ab-s0c4", "abend", "S0C4", "Protection Exception", "Invalid memory access — often subscript out of range, missing/mismatched LINKAGE parameter, or referencing an unopened file FD.", "cobol", "modules/module-16-interviews.html"),
        ("ab-s0c7", "abend", "S0C7", "Data Exception", "Invalid numeric bytes in packed/zoned decimal arithmetic (e.g., spaces, low-values, or unvalidated REDEFINES).", "cobol", "modules/module-16-interviews.html"),
        ("ab-s0cb", "abend", "S0CB", "Divide by Zero", "Division operation attempted with a zero divisor without a guard or ON SIZE ERROR.", "cobol", "modules/module-08-arith.html"),
        ("ab-s322", "abend", "S322", "CPU Time Limit Exceeded", "Job or step exhausted CPU TIME allowance — check for infinite PERFORM loops before raising TIME.", "jcl", "JCL/modules/module-03-job-exec.html"),
        ("ab-s806", "abend", "S806", "Load Module Not Found", "System could not locate requested program/called module in STEPLIB/JOBLIB/linklist (commonly reason 04).", "jcl", "JCL/modules/module-03-job-exec.html"),
        ("ab-sb37", "abend", "SB37", "No Space / End of Volume", "Output data set ran out of space and could not extend onto another volume.", "jcl", "JCL/modules/module-07-space.html"),
        ("ab-sd37", "abend", "SD37", "No Secondary Space", "Primary space filled and no secondary allocation was specified.", "jcl", "JCL/modules/module-07-space.html"),
        ("ab-se37", "abend", "SE37", "Max Extents / Directory Full", "Data set reached maximum extents or PDS directory ran out of blocks. Inspect IEC032I reason code.", "jcl", "JCL/modules/module-07-space.html"),
        # COBOL File Status Codes
        ("fs-00", "filestatus", "00", "Successful I/O", "File operation completed cleanly with no error or special condition.", "cobol", "modules/module-12-files.html"),
        ("fs-02", "filestatus", "02", "Duplicate Key (Allowed)", "Indexed file READ/WRITE succeeded, and alternate key with DUPLICATES has more matching records.", "cobol", "modules/module-12-files.html"),
        ("fs-10", "filestatus", "10", "End of File (EOF)", "Sequential READ reached end of file. Do not re-process the prior record buffer.", "cobol", "modules/module-12-files.html"),
        ("fs-22", "filestatus", "22", "Duplicate Primary Key", "WRITE attempted to insert an indexed record with an existing unique primary key.", "cobol", "modules/module-12-files.html"),
        ("fs-23", "filestatus", "23", "Record Not Found", "Random READ/START/DELETE could not locate the requested key in VSAM/indexed file.", "cobol", "modules/module-12-files.html"),
        ("fs-35", "filestatus", "35", "File Not Found on OPEN", "Non-optional INPUT/I-O/EXTEND file is missing (check DD name, catalog, and JCL overrides).", "cobol", "modules/module-12-files.html"),
        ("fs-39", "filestatus", "39", "File Attribute Mismatch", "OPEN failed because FD definition (LRECL/RECFM/organization/key) conflicts with physical data set.", "cobol", "modules/module-12-files.html"),
        ("fs-46", "filestatus", "46", "READ After EOF", "Sequential READ attempted after hitting end-of-file without reposition/reopen.", "cobol", "modules/module-12-files.html"),
        ("fs-47", "filestatus", "47", "READ on Unopened / Output File", "READ issued on a file not opened INPUT or I-O.", "cobol", "modules/module-12-files.html"),
        # JCL Quick Rules
        ("jcl-disp", "jcl", "DISP", "(status, normal, abnormal)", "Status: NEW, OLD, SHR, MOD. Normal/abnormal: CATLG, KEEP, DELETE, PASS, UNCATLG.", "jcl", "JCL/modules/module-06-disp.html"),
        ("jcl-cond", "jcl", "COND", "COND=(code,op,step)", "Literal goes on the LEFT: if true, the step is BYPASSED. Prefer IF/THEN/ELSE for readable positive logic.", "jcl", "JCL/modules/module-10-conditions.html"),
        ("jcl-gdg", "jcl", "GDG", "Relative Generations", "(0) current, (-1) previous, (+1) new generation created in the job. Watch GDGBIAS (JOB vs STEP) on restarts.", "jcl", "JCL/modules/module-09-gdg.html"),
        ("jcl-rdw", "jcl", "RDW", "VB Record Position Offset", "In DFSORT/ICETOOL, VB records put the 4-byte RDW in positions 1–4, so payload starts at byte 5.", "jcl", "JCL/modules/module-13-dfsort.html"),
        ("jcl-lib", "jcl", "STEPLIB", "Program Search Precedence", "Step-level STEPLIB overrides JOBLIB for that step. JCLLIB searches PROCs/INCLUDEs, not load modules.", "jcl", "JCL/modules/module-11-procedures.html"),
        ("jcl-rlse", "jcl", "RLSE", "Release Unused Space", "Releases unused allocated space when the data set closes on normal completion (handy for temp/oversized files).", "jcl", "JCL/modules/module-07-space.html"),
        # VSAM Quick Rules
        ("vsam-ksds", "vsam", "KSDS", "Key-Sequenced Data Set", "VSAM records stored in key sequence via an index component and data component; supports sequential, random, and dynamic access.", "vsam", "VSAM/modules/module-01-create-load.html"),
        ("vsam-idcams", "vsam", "IDCAMS", "Access Method Services Utility", "Defines, repros, prints, alters, verifies, and deletes VSAM clusters and alternate indexes (DEFINE CLUSTER, REPRO, LISTCAT).", "vsam", "VSAM/modules/module-01-create-load.html"),
        ("vsam-fs97", "vsam", "FS 97", "Implicit VERIFY on OPEN", "OPEN succeeded after VSAM ran an implicit VERIFY on a cluster that had not been closed cleanly.", "vsam", "VSAM/modules/module-03-batch-recovery.html"),
        # CICS Quick Rules
        ("cics-bms", "cics", "BMS", "Basic Mapping Support", "Defines 3270 screen layouts (DFHMSD/DFHMDI/DFHMDF) generating physical maps for runtime and symbolic copybooks for COBOL.", "cics", "CICS/modules/module-04-bms-screens.html"),
        ("cics-pseudo", "cics", "RETURN", "Pseudo-Conversational Flow", "Send the screen, RETURN TRANSID(...) with COMMAREA/channels, and free the task while waiting for human input.", "cics", "CICS/modules/module-05-pseudo-conversational.html"),
        ("cics-eib", "cics", "EIBCALEN", "Incoming COMMAREA Length", "Always inspect EIBCALEN before reading DFHCOMMAREA — 0 indicates the initial turn with no passed state.", "cics", "CICS/modules/module-05-pseudo-conversational.html"),
        ("cics-resp", "cics", "RESP", "Command Error Checking", "Code RESP/RESP2 on EXEC CICS commands (e.g. DFHRESP(NORMAL), NOTFND, MAPFAIL) instead of relying on implicit HANDLE ABEND.", "cics", "CICS/modules/module-06-command-errors.html"),
    ]
    out: list[dict[str, Any]] = []
    for cid, kind, code, title, detail, track, url in entries:
        out.append(
            {
                "id": cid,
                "category": kind,
                "code": code,
                "title": title,
                "summary": detail,
                "track": track,
                "sourceUrl": url,
                "keywords": f"{kind} {code} {title} {detail} {track}".lower(),
            }
        )
    return out


def build_file_index() -> list[dict[str, Any]]:
    """Lightweight manifest of syncable library files for delta updates on mobile/desktop."""
    skip_dirs = {".git", ".github", "data", "tools", "__pycache__", "node_modules"}
    items: list[dict[str, Any]] = []
    for p in sorted(ROOT.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(ROOT)
        if any(part in skip_dirs for part in rel.parts):
            continue
        if rel.name == "mainframe-mastery.ico":
            continue
        if p.suffix.lower() not in (TEXT_EXTS | {".png", ".jpg", ".webp", ".ico"}):
            continue
        raw = p.read_bytes()
        items.append(
            {
                "path": rel.as_posix(),
                "bytes": len(raw),
                "hash": sha256_bytes(raw)[:10],
            }
        )
    return items


def build_all() -> tuple[dict[str, Any], dict[str, Any], dict[str, Any], dict[str, Any]]:
    cobol_mods, cobol_snips = collect_cobol_modules()
    jcl_mods, jcl_snips = collect_jcl_modules()
    db2_mods, db2_snips = collect_db2_modules()
    vsam_mods, vsam_snips = collect_structured_track("vsam", "VSAM", "VSAM", interview_mod_num=5)
    cics_mods, cics_snips = collect_structured_track("cics", "CICS", "CICS")
    cheatcodes = build_cheatcodes()

    # Add curated cheat-code flash snippets (super crisp for lock-screen notifications!)
    cheat_snips: list[dict[str, Any]] = []
    for cc in cheatcodes:
        if cc["category"] in ("sqlcode", "abend", "filestatus"):
            track = cc["track"]
            mod_id = "cobol-12" if cc["category"] == "filestatus" else ("db2-09" if cc["code"] == "+100" else f"{track}-01")
            cheat_snips.append(
                {
                    "id": f"code-{cc['id']}",
                    "type": "code",
                    "track": track,
                    "moduleId": mod_id,
                    "role": "common",
                    "band": "2-4",
                    "badge": f"{cc['category'].upper()} · {cc['code']}",
                    "title": f"{cc['code']} — {cc['title']}",
                    "body": trim_sentence(cc["summary"], 175),
                    "answer": f"{cc['code']} ({cc['title']}): {cc['summary']}",
                    "sourceUrl": cc["sourceUrl"],
                    "tags": [track, cc["category"], cc["code"].lower(), "cheatcode"],
                    "illustration": illustration_for(mod_id, track),
                    "sourceHash": short_hash(cc["code"] + "|" + cc["summary"]),
                }
            )

    all_modules = cobol_mods + jcl_mods + db2_mods + vsam_mods + cics_mods
    all_snippets = cobol_snips + jcl_snips + db2_snips + vsam_snips + cics_snips + cheat_snips

    # Deduplicate snippets by id deterministically
    seen_ids: set[str] = set()
    dedup_snippets: list[dict[str, Any]] = []
    for s in all_snippets:
        if s["id"] not in seen_ids:
            seen_ids.add(s["id"])
            dedup_snippets.append(s)

    tracks = [
        {
            "id": "cobol",
            "title": "COBOL",
            "subtitle": "15 core modules + banking capstone + interview workshop",
            "homeUrl": "index.html#roadmap",
            "status": "available",
            "availableCount": sum(1 for m in cobol_mods if m["status"] == "available"),
            "totalCount": len(cobol_mods),
            "illustration": illustration_for("track-cobol", "cobol"),
            "accent": "#2E9B6E",
        },
        {
            "id": "jcl",
            "title": "JCL",
            "subtitle": "17 teaching modules + banking capstone + interview workshop",
            "homeUrl": "JCL/index.html",
            "status": "available",
            "availableCount": sum(1 for m in jcl_mods if m["status"] == "available"),
            "totalCount": len(jcl_mods),
            "illustration": illustration_for("track-jcl", "jcl"),
            "accent": "#0071E3",
        },
        {
            "id": "db2",
            "title": "Db2",
            "subtitle": "SQL, embedded COBOL, compile/bind/run, cursors, capstone & interviews",
            "homeUrl": "DB2/index.html",
            "status": "available" if db2_mods and all(m["status"] == "available" for m in db2_mods) else "in_progress",
            "availableCount": sum(1 for m in db2_mods if m["status"] == "available"),
            "totalCount": len(db2_mods),
            "illustration": illustration_for("track-db2", "db2"),
            "accent": "#4F6B95",
        },
        {
            "id": "vsam",
            "title": "VSAM",
            "subtitle": "Create/load, COBOL processing, batch recovery, refresher & interviews",
            "homeUrl": "VSAM/index.html" if vsam_mods else None,
            "status": "available" if vsam_mods and all(m["status"] == "available" for m in vsam_mods) else ("in_progress" if vsam_mods else "planned"),
            "availableCount": sum(1 for m in vsam_mods if m["status"] == "available"),
            "totalCount": len(vsam_mods),
            "illustration": illustration_for("track-vsam", "vsam"),
            "accent": "#D97706",
        },
        {
            "id": "cics",
            "title": "CICS",
            "subtitle": "BMS maps, pseudo-conversational flows, RESP errors & online banking",
            "homeUrl": "CICS/index.html" if cics_mods else None,
            "status": "available" if cics_mods and all(m["status"] == "available" for m in cics_mods) else ("in_progress" if cics_mods else "planned"),
            "availableCount": sum(1 for m in cics_mods if m["status"] == "available"),
            "totalCount": len(cics_mods),
            "illustration": illustration_for("track-cics", "cics"),
            "accent": "#6B7280",
        },
    ]

    file_index = build_file_index()
    illustration_files = sorted(norm_rel(p) for p in TOPICS_DIR.glob("*") if p.is_file() and p.suffix.lower() in {".png", ".jpg", ".webp"}) if TOPICS_DIR.exists() else []

    stats = {
        "availableModules": sum(1 for m in all_modules if m["status"] == "available"),
        "plannedModules": sum(1 for m in all_modules if m["status"] == "planned"),
        "snippets": len(dedup_snippets),
        "snippetsByType": {
            t: sum(1 for s in dedup_snippets if s["type"] == t)
            for t in ("pitfall", "recall", "code", "scenario")
        },
        "cheatCodes": len(cheatcodes),
        "illustrations": len(illustration_files),
        "trackedFiles": len(file_index),
        "totalBytes": sum(item["bytes"] for item in file_index),
    }

    # Compute deterministic content hash covering tracks, modules, snippets, cheatcodes & files
    fingerprint_obj = {
        "tracks": tracks,
        "modules": all_modules,
        "snippets": dedup_snippets,
        "cheatcodes": cheatcodes,
        "fileIndex": file_index,
    }
    content_hash = sha256_text(json.dumps(fingerprint_obj, sort_keys=True, ensure_ascii=False))[:16]

    # Preserve existing libraryVersion & builtAt if content has not changed
    existing_version_path = DATA_DIR / "version.json"
    library_version = "2026.12.21.1"
    built_at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    if existing_version_path.exists():
        try:
            prev = load_json(existing_version_path)
            if prev.get("contentHash") == content_hash:
                library_version = prev.get("libraryVersion", library_version)
                built_at = prev.get("builtAt", built_at)
            else:
                today = datetime.now(timezone.utc).strftime("%Y.%m.%d")
                prev_ver = str(prev.get("libraryVersion", ""))
                if prev_ver.startswith(today + "."):
                    try:
                        seq = int(prev_ver.split(".")[-1]) + 1
                    except ValueError:
                        seq = 1
                    library_version = f"{today}.{seq}"
                else:
                    library_version = f"{today}.1"
        except Exception:
            pass

    version_doc = {
        "schemaVersion": SCHEMA_VERSION,
        "libraryVersion": library_version,
        "contentHash": content_hash,
        "builtAt": built_at,
        "stats": stats,
        "endpoints": {
            "catalog": "data/catalog.json",
            "snippets": "data/snippets.json",
            "cheatcodes": "data/cheatcodes.json",
        },
    }

    catalog_doc = {
        "schemaVersion": SCHEMA_VERSION,
        "libraryVersion": library_version,
        "contentHash": content_hash,
        "builtAt": built_at,
        "stats": stats,
        "tracks": tracks,
        "modules": all_modules,
        "fileIndex": file_index,
    }

    snippets_doc = {
        "schemaVersion": SCHEMA_VERSION,
        "libraryVersion": library_version,
        "contentHash": content_hash,
        "builtAt": built_at,
        "count": len(dedup_snippets),
        "snippets": dedup_snippets,
    }

    cheatcodes_doc = {
        "schemaVersion": SCHEMA_VERSION,
        "libraryVersion": library_version,
        "contentHash": content_hash,
        "builtAt": built_at,
        "count": len(cheatcodes),
        "entries": cheatcodes,
    }

    return version_doc, catalog_doc, snippets_doc, cheatcodes_doc


def main() -> int:
    ap = argparse.ArgumentParser(description="Build Mainframe Mastery catalog, snippets, and cheat-code index.")
    ap.add_argument("--check", action="store_true", help="Exit non-zero if generated data/ files are out of date.")
    args = ap.parse_args()

    version_doc, catalog_doc, snippets_doc, cheatcodes_doc = build_all()
    outputs = [
        (DATA_DIR / "version.json", version_doc),
        (DATA_DIR / "catalog.json", catalog_doc),
        (DATA_DIR / "snippets.json", snippets_doc),
        (DATA_DIR / "cheatcodes.json", cheatcodes_doc),
    ]

    if args.check:
        stale: list[str] = []
        for path, doc in outputs:
            expected = json.dumps(doc, indent=2, ensure_ascii=False) + "\n"
            if not path.exists() or path.read_text(encoding="utf-8") != expected:
                stale.append(norm_rel(path))
        if stale:
            print("Stale library files:", ", ".join(stale), file=sys.stderr)
            return 1
        print(f"Library up to date ({version_doc['libraryVersion']} / {version_doc['contentHash']}).")
        return 0

    for path, doc in outputs:
        write_json(path, doc)

    s = version_doc["stats"]
    print(f"Built Mainframe Mastery Library {version_doc['libraryVersion']} ({version_doc['contentHash']})")
    print(f"  Modules:     {s['availableModules']} available, {s['plannedModules']} planned")
    print(f"  Snippets:    {s['snippets']} total {s['snippetsByType']}")
    print(f"  Cheat codes: {s['cheatCodes']}")
    print(f"  Visuals:     {s['illustrations']} topic illustrations")
    print(f"  Files:       {s['trackedFiles']} tracked ({s['totalBytes'] / (1024 * 1024):.2f} MB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
