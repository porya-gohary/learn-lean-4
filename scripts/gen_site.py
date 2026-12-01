"""Generate the website's lesson and solution pages from the .lean files.

Each `.lean` file is turned into a "literate" Markdown page:
  * top-level block comments  /- ... -/  and  /-! ... -/  become Markdown text,
  * everything else becomes highlighted Lean code blocks.
Doc comments  /-- ... -/  stay inside the code, as they belong to a declaration.

Usage (from the repository root):
    python scripts/gen_site.py
then
    mkdocs serve        # or: mkdocs build

The generated pages go to docs/lessons/ and docs/solutions/ (git-ignored).
In GitHub Actions, GITHUB_REPOSITORY and GITHUB_REF_NAME are set automatically,
which adds "Open in the Lean web editor" and "View on GitHub" buttons to each page.
"""
from __future__ import annotations

import os
import re
import shutil
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
LANG = "lean4"  # Pygments lexer alias (Pygments >= 2.18)

REPO = os.environ.get("GITHUB_REPOSITORY", "")          # e.g. "user/repo"
BRANCH = os.environ.get("GITHUB_REF_NAME", "main") or "main"

LESSONS = [
    "LeanCourse/L01_FirstSteps.lean",
    "LeanCourse/L02_TypesAndStructures.lean",
    "LeanCourse/L03_RecursionAndLists.lean",
    "LeanCourse/L04_TypeClasses.lean",
    "LeanCourse/L05_ProgramsAndIO.lean",
    "LeanCourse/L06_PropositionsAndProofs.lean",
    "LeanCourse/L07_Tactics.lean",
    "LeanCourse/L08_Induction.lean",
    "LeanCourse/L09_DependentTypes.lean",
    "Mathlib_Track/L10_Mathlib.lean",
    "LeanCourse/L11_Capstone.lean",
]
SOLUTIONS = {
    "L01": "Solutions/S01_FirstSteps.lean",
    "L02": "Solutions/S02_TypesAndStructures.lean",
    "L03": "Solutions/S03_RecursionAndLists.lean",
    "L04": "Solutions/S04_TypeClasses.lean",
    "L05": "Solutions/S05_ProgramsAndIO.lean",
    "L06": "Solutions/S06_PropositionsAndProofs.lean",
    "L07": "Solutions/S07_Tactics.lean",
    "L08": "Solutions/S08_Induction.lean",
    "L09": "Solutions/S09_DependentTypes.lean",
    "L10": "Mathlib_Track/S10_Mathlib_Solutions.lean",
    "L11": "Solutions/S11_Capstone.lean",
}
# Extra files appended to a lesson page: lesson id -> (heading, file)
EXTRAS = {"L05": ("The game: `Main.lean`", "Main.lean")}

DASH_LINE = re.compile(r"^\s*-{10,}\s*$")
LIST_ITEM = re.compile(r"^\s*([*+-]|\d+\.)\s+\S")


def dedent(lines: list[str]) -> list[str]:
    indents = [len(l) - len(l.lstrip(" ")) for l in lines if l.strip()]
    cut = min(indents) if indents else 0
    return [l[cut:] if l.strip() else "" for l in lines]


def split_literate(src: str) -> list[tuple[str, str]]:
    """Split a Lean file into ("text", markdown) and ("code", lean) chunks."""
    chunks: list[tuple[str, list[str]]] = []
    lines = src.splitlines()
    i = 0
    code: list[str] = []

    def flush_code():
        nonlocal code
        if any(l.strip() for l in code):
            chunks.append(("code", code))
        code = []

    while i < len(lines):
        line = lines[i]
        if (line.startswith("/-") and not line.startswith("/--")):
            # top-level prose comment
            flush_code()
            body = line[3:] if line.startswith("/-!") else line[2:]
            text: list[str] = []
            if body.rstrip().endswith("-/"):
                text.append(body.rstrip()[:-2])
            else:
                text.append(body)
                i += 1
                while i < len(lines):
                    l = lines[i]
                    if l.rstrip().endswith("-/"):
                        text.append(l.rstrip()[:-2])
                        break
                    text.append(l)
                    i += 1
            chunks.append(("text", text))
        else:
            code.append(line)
        i += 1
    flush_code()

    out: list[tuple[str, str]] = []
    for kind, ls in chunks:
        if kind == "text":
            ls = [l for l in dedent(ls) if not DASH_LINE.match(l)]
            # Python-Markdown (unlike GitHub) needs a blank line before a list or table
            fixed: list[str] = []
            for l in ls:
                starts_block = bool(LIST_ITEM.match(l) or l.startswith("|"))
                if starts_block and fixed and fixed[-1].strip() \
                        and not LIST_ITEM.match(fixed[-1]) and not fixed[-1].startswith("|") \
                        and not fixed[-1].startswith("  "):
                    fixed.append("")
                fixed.append(l)
            md = "\n".join(fixed).strip()
            if md:
                out.append(("text", md))
        else:
            # drop the outer `namespace X` / `end X` lines: noise on a web page
            ls = [l for l in ls if not re.match(r"^(namespace|end) [LS]\d\d\w*\s*$", l)]
            while ls and not ls[0].strip():
                ls.pop(0)
            while ls and not ls[-1].strip():
                ls.pop()
            if ls:
                out.append(("code", "\n".join(ls)))
    return out


def to_markdown(chunks: list[tuple[str, str]], title_fallback: str) -> tuple[str, str]:
    """Join chunks; keep only the first H1, demote later ones. Returns (title, body)."""
    title = None
    parts: list[str] = []
    for kind, s in chunks:
        if kind == "code":
            parts.append(f"```{LANG}\n{s}\n```")
            continue
        new = []
        in_fence = False
        for l in s.splitlines():
            if l.startswith("```"):
                in_fence = not in_fence
            if not in_fence and l.startswith("# "):
                if title is None:
                    title = l[2:].strip()
                    continue          # the title is emitted separately
                l = "#" + l           # demote extra H1s (e.g. "# EXERCISES")
            new.append(l)
        parts.append("\n".join(new).strip())
    return (title or title_fallback), "\n\n".join(p for p in parts if p)


def links_box(rel: str, solution_page: str | None) -> str:
    buttons = []
    if REPO:
        raw = f"https://raw.githubusercontent.com/{REPO}/{BRANCH}/{rel}"
        live = "https://live.lean-lang.org/#url=" + urllib.parse.quote(raw, safe="")
        buttons.append(f"[Open in the Lean web editor]({live}){{ .md-button .md-button--primary }}")
        buttons.append(f"[View on GitHub](https://github.com/{REPO}/blob/{BRANCH}/{rel}){{ .md-button }}")
    if solution_page:
        buttons.append(f"[Solutions]({solution_page}){{ .md-button }}")
    lines = [f'!!! abstract "Work on this lesson"',
             f"    Source file: `{rel}`. Open it in VS Code (see [Setup](../00-setup.md)),",
             "    or in the browser with the button below. Replace every `sorry` in the exercises.",
             ""]
    if buttons:
        lines.append("    " + " ".join(buttons))
    return "\n".join(lines)


def solution_box(rel: str, lesson_page: str) -> str:
    buttons = [f"[Back to the lesson]({lesson_page}){{ .md-button }}"]
    if REPO:
        buttons.append(f"[View on GitHub](https://github.com/{REPO}/blob/{BRANCH}/{rel}){{ .md-button }}")
    return "\n".join([
        '!!! warning "Try the exercises first!"',
        f"    These are the solutions from `{rel}`. Reading them before trying is the",
        "    fastest way to learn nothing.",
        "",
        "    " + " ".join(buttons),
    ])


def page_name(rel: str) -> str:
    return Path(rel).stem + ".md"


def main() -> None:
    for sub in ("lessons", "solutions"):
        d = DOCS / sub
        if d.exists():
            shutil.rmtree(d)
        d.mkdir(parents=True)

    for rel in LESSONS:
        lid = Path(rel).stem[:3]                     # "L01"
        sol_rel = SOLUTIONS.get(lid)
        sol_page = f"../solutions/{page_name(sol_rel)}" if sol_rel else None
        src = (ROOT / rel).read_text(encoding="utf-8")
        title, body = to_markdown(split_literate(src), Path(rel).stem)
        extra = ""
        if lid in EXTRAS:
            heading, xrel = EXTRAS[lid]
            xt, xbody = to_markdown(split_literate((ROOT / xrel).read_text(encoding="utf-8")), xrel)
            extra = f"\n\n## {heading}\n\n" + xbody
        md = f"# {title}\n\n{links_box(rel, sol_page)}\n\n{body}{extra}\n"
        (DOCS / "lessons" / page_name(rel)).write_text(md, encoding="utf-8")

        if sol_rel:
            ssrc = (ROOT / sol_rel).read_text(encoding="utf-8")
            _, sbody = to_markdown(split_literate(ssrc), "")
            stitle = f"Solutions: {title.split('—', 1)[-1].strip()}" if "—" in title else f"Solutions {lid}"
            smd = f"# {stitle}\n\n{solution_box(sol_rel, '../lessons/' + page_name(rel))}\n\n{sbody}\n"
            (DOCS / "solutions" / page_name(sol_rel)).write_text(smd, encoding="utf-8")

    print(f"Generated {len(LESSONS)} lesson pages and {len(SOLUTIONS)} solution pages in {DOCS}")


if __name__ == "__main__":
    main()
