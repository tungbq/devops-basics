#!/usr/bin/env python3
"""Check the finished site: every page needs its own title, description and share image.

    mkdocs build && python3 tools/check-page-metadata.py site
"""
import collections
import pathlib
import sys
from html.parser import HTMLParser


class Head(HTMLParser):
    def __init__(self):
        super().__init__()
        self.title, self.meta, self.in_title = "", {}, False

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "title" and not self.title:
            self.in_title = True
        if tag == "meta":
            self.meta[attrs.get("name") or attrs.get("property")] = attrs.get("content") or ""

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False

    def handle_data(self, data):
        if self.in_title:
            self.title += data


site = pathlib.Path(sys.argv[1])
problems, seen = [], collections.defaultdict(list)
checked, pages = 0, sorted(site.rglob("index.html"))
for path in pages:
    name = str(path.parent.relative_to(site))
    head = Head()
    head.feed(path.read_text())
    if "mkdocs" not in head.meta.get("generator", ""):
        continue  # an example web page, not a page of this site
    checked += 1
    description = head.meta.get("description", "")
    seen["title", head.title].append(name)
    seen["description", description].append(name)
    if len(description) < 50:
        problems.append(f"{name}: description is missing or too short: {description!r}")
    image = head.meta.get("og:image", "")
    if not (site / image.split("/", 3)[-1]).is_file():
        problems.append(f"{name}: no share image")
for (kind, text), names in seen.items():
    if len(names) > 1:
        problems.append(f"same {kind} on {', '.join(names)}: {text!r}")

print(*problems, f"{checked} pages checked, {len(problems)} problems", sep="\n")
sys.exit(bool(problems) or not checked)
