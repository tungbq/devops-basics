"""MkDocs hook: give every page its own search title and description.

A page that sets `title` or `description` in its front matter keeps them. For the
rest, the title comes from the topic and folder, and the description from the
first sentences of the page.
"""
import html
import re

from mkdocs.plugins import event_priority

MAX_DESCRIPTION = 160
ENOUGH_DESCRIPTION = 90


def topic_names(nav):
    """Map a topic folder to its name in the navigation: {"k8s": "Kubernetes"}."""
    names = {}
    for item in nav:
        for title, value in item.items():
            if isinstance(value, list):
                names.update(topic_names(value))
            elif match := re.fullmatch(r"topics/([^/]+)/README\.md", value):
                names[match[1]] = title
    return names


def heading(markdown):
    match = re.search(r"^# +(.+?)\s*#*$", without_code(markdown), re.MULTILINE)
    return plain(match[1]) if match else None


def without_code(markdown):
    return re.sub(r"^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$", "", markdown, flags=re.MULTILINE | re.DOTALL)


def plain(text):
    text = re.sub(r"!\[[^\]]*\]\([^)]*\)", "", text)
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"<[^>]+>|[*`]|\{[^}]*\}", "", text)
    return re.sub(r"\s+", " ", html.unescape(text)).strip()


def title_for(path, markdown, names):
    own = heading(markdown)
    parts = path.split("/")
    if parts[0] != "topics" or len(parts) < 3:
        return own
    topic = names.get(parts[1], parts[1])
    folder = "/".join(parts[2:-1])
    if parts[-1] == "README.md":
        if not folder:
            return f"{topic} basics, examples and exercises"
        if folder == "practice":
            count = len(re.findall(r"^#+ Exercise \d", markdown, re.MULTILINE))
            solved = " with solutions" if "Solution" in markdown else ""
            return f"{topic} practice: {count} exercises{solved}" if count else f"{topic} practice"
        if folder == "basics":
            return f"{topic} basics: hands-on example"
        if folder == "advanced":
            return f"{topic} beyond the basics"
    own = own or re.sub(r"[-_]", " ", parts[-2]).capitalize()
    return own if topic.lower() in own.lower() else f"{own} ({topic})"


def sentences(markdown):
    """Yield the readable text of a page, block by block."""
    for block in re.split(r"\n\s*\n", without_code(markdown)):
        lines = []
        for line in block.strip().split("\n"):
            line = line.strip()
            if re.match(r"#|\||<|!|>|:|-{3}|\{|\(|\*\*You need|New to ", line):
                continue
            text = plain(re.sub(r"^([-*+]|\d+\.)\s+", "", line))
            # A line that is mostly a link says nothing in a search result
            text = re.sub(r"\S*https?://\S+", "", text).strip(" :-")
            if len(text) > 20:
                lines.append(text if text.endswith((".", "!", "?", ",")) else text + ".")
        if lines:
            yield " ".join(lines)


def shorten(text):
    if len(text) <= MAX_DESCRIPTION:
        return text
    cut = text[: MAX_DESCRIPTION + 1]
    end = max(cut.rfind(". "), cut.rfind("? "), cut.rfind("! "))
    if end >= ENOUGH_DESCRIPTION:
        return cut[: end + 1]
    return cut[: MAX_DESCRIPTION - 1].rsplit(" ", 1)[0].rstrip(" ,;:-") + "…"


def description_for(title, markdown):
    text = ""
    for part in sentences(markdown):
        text = f"{text} {part}".strip()
        if len(text) >= ENOUGH_DESCRIPTION:
            break
    if len(text) < 50:
        end = "" if title.endswith(("?", "!", ".")) else "."
        text = f"{title}{end} {text} Notes and examples from DevOps Basics, free and open source.".replace("  ", " ")
    # The theme writes this into an HTML attribute without escaping quotes
    return shorten(text).replace('"', "'")


# Before the social plugin, which draws the title and description on the share image.
@event_priority(100)
def on_page_markdown(markdown, page, config, files):
    if page.is_homepage:
        return
    title = page.meta.get("title") or title_for(page.file.src_uri, markdown, topic_names(config.nav))
    title = title or page.title
    page.meta["title"] = title
    page.meta.setdefault("description", description_for(title, markdown))
