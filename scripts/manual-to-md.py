#!/usr/bin/env python3
"""Convert the Orange Pi 6 Plus Linux manual PDF to per-section Markdown plus images.

Usage: manual-to-md.py <manual.pdf> <out-dir>
Needs poppler's pdftohtml. Output is a best-effort conversion: headings, text,
shell blocks (detected by prompt) and images placed by page position.
"""
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from xml.etree import ElementTree as ET

PDF, OUT = Path(sys.argv[1]), Path(sys.argv[2])
HEAD = re.compile(r"^(\d+(?:\.\d+)*)\.\s+(\S.*)$")
PROMPT = re.compile(r"^(\S+@\S+[:~].*?[$#]|[$#])\s|^\S+@\S+:\S*[$#]$")
PROSE = re.compile(r"^(\d+\)|[a-z][.)]\s|[A-Z][a-z]+ [a-z]+ [a-z]+)")


def load_toc(pdf):
    txt = subprocess.run(["pdftotext", "-layout", "-f", "2", "-l", "7", str(pdf), "-"],
                         check=True, capture_output=True, text=True).stdout
    toc = {}
    for ln in txt.splitlines():
        m = re.match(r"^\s*(\d+(?:\.\d+)*)\.\s+\.?\s*(\S.*)$", ln)
        if m:
            toc.setdefault(m.group(1), re.sub(r"[^a-z0-9]", "", m.group(2).lower())[:14])
    return toc


def slug(s):
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")[:48]


def page_items(page):
    items = []
    for e in (x for x in page if x.tag in ("image", "text")):
        top, left = int(e.get("top")), int(e.get("left"))
        if top < 100 or top > 1100:
            continue
        if e.tag == "image":
            if int(e.get("width")) >= 60 and int(e.get("height")) >= 40:
                items.append((top, left, "img", e.get("src")))
        elif e.tag == "text":
            t = "".join(e.itertext()).strip()
            if t:
                items.append((top, left, "txt", t, int(e.get("height"))))
    items.sort(key=lambda i: (i[0], i[1]))
    return items


def lines_of(items):
    out, group = [], []

    def flush():
        if not group:
            return
        group.sort(key=lambda i: i[1])
        out.append(("line", group[0][0],
                    {"top": group[0][0], "left": group[0][1], "parts": [g[3] for g in group]}))
        group.clear()

    for it in items:
        if it[2] == "img":
            flush()
            out.append(("img", it[0], it[3]))
        elif group and abs(it[0] - group[0][0]) > 6:
            flush()
            group.append(it)
        else:
            group.append(it)
    flush()
    return out


def main():
    toc = load_toc(PDF)
    seen = set()
    tmp = Path(tempfile.mkdtemp())
    subprocess.run(["pdftohtml", "-xml", "-nodrm", "-c", str(PDF), str(tmp / "o")],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    root = ET.parse(tmp / "o.xml").getroot()
    sections, cur = [], None  # each: dict(title, depth, body[])
    in_code = False
    prev_top = 0

    def start(num, title):
        nonlocal cur, in_code
        depth = num.count(".") + 1
        if depth <= 2:
            cur = {"num": num, "title": title, "body": []}
            sections.append(cur)
            cur["body"].append(f"# {num}. {title}\n")
        else:
            cur["body"].append(f"\n{'#' * min(depth, 6)} {num}. {title}\n")
        in_code = False

    for page in root.iter("page"):
        pno = int(page.get("number"))
        if pno <= 7:  # cover + catalogue
            continue
        first = True
        for kind, top, obj in lines_of(page_items(page)):
            if cur is None:
                cur = {"num": "0", "title": "front", "body": []}
                sections.append(cur)
            body = cur["body"]
            if first:
                prev_top, first = top, False
            if kind == "img":
                if in_code:
                    body.append("```\n")
                    in_code = False
                body.append("")
                dst = f"p{pno:03d}-{Path(obj).stem.split('_')[-1]}.jpg"
                (OUT / "img").mkdir(parents=True, exist_ok=True)
                shutil.copy(tmp / obj, OUT / "img" / dst)
                body.append(f"\n![p{pno}](img/{dst})\n")
                continue
            text = " ".join(obj["parts"])
            m = HEAD.match(text)
            if m and m.group(1) not in seen and m.group(1) in toc and obj["left"] <= 140 \
                    and re.sub(r"[^a-z0-9]", "", m.group(2).lower()).startswith(toc[m.group(1)][:10]):
                seen.add(m.group(1))
                if in_code:
                    body.append("```\n")
                start(m.group(1), m.group(2))
                body = cur["body"]
                prev_top = top
                continue
            if PROMPT.match(text) and not in_code:
                body.append("\n```console")
                in_code = True
            elif in_code and (top - prev_top > 45 or PROSE.match(text)) and not PROMPT.match(text):
                body.append("```\n")
                in_code = False
            if not in_code and top - prev_top > 40:
                body.append("")
            body.append(text)
            prev_top = top
    if in_code:
        cur["body"].append("```\n")
    shutil.rmtree(tmp)

    OUT.mkdir(parents=True, exist_ok=True)
    index = ["# Orange Pi 6 Plus Linux System User Manual v0.7\n",
             "Converted from the vendor PDF by `scripts/manual-to-md.py`. Best effort: check the PDF for tables and exact command blocks.\n",
             "| Section | File |", "|---|---|"]
    for s in sections:
        n = s["num"].replace(".", "-")
        name = f"{int(s['num'].split('.')[0]):02d}-{n}-{slug(s['title'])}.md" if s["num"] != "0" else "00-front.md"
        (OUT / name).write_text("\n".join(s["body"]) + "\n")
        index.append(f"| {s['num']} {s['title']} | [{name}]({name}) |")
    (OUT / "README.md").write_text("\n".join(index) + "\n")
    print(len(sections), "sections")


main()
