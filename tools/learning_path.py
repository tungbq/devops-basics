"""MkDocs hook: facts for the home page, and progress on the learning path.

The home page takes its steps, labs and topic counts from the content itself, so
they cannot go out of date. Step pages get a progress bar and a "done" button.
"""
import html
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
STEP_PAGE = re.compile(r"getting-started/0(\d)-([a-z]+)\.md")
# Groups with few or very general topics are shown together on the home page
SMALL_GROUPS = ("Streaming & Messaging", "Architecture & Practices", "Other Tools")


def path_steps():
    """Read the steps from the table of the overview page."""
    text = (ROOT / "getting-started/README.md").read_text()
    rows = re.findall(r"^\| \[(\d)\. (\w+)\]\(\./([\w-]+)\.md\) \| (.+?) \| \"(.+?)\" \|$", text, re.MULTILINE)
    return [
        {"number": number, "name": name, "url": f"getting-started/{page}/", "task": task}
        for number, name, page, task, _ in rows
    ]


def labs():
    """Read the error messages from the table of the main README."""
    text = (ROOT / "README.md").read_text()
    rows = re.findall(r"^\| (.+?) \| \[(.+?)\]\(\./(labs/[\w-]+/)\) \|$", text, re.MULTILINE)
    return [{"error": re.sub(r"`(.+?)`", r"<code>\1</code>", error), "tool": tool, "url": url} for error, tool, url in rows]


def topic_groups(nav):
    topics = next(value for item in nav for name, value in item.items() if name == "Topics")
    groups, more = [], {"name": "Practices and more", "topics": []}
    for item in topics:
        for name, pages in item.items():
            if not isinstance(pages, list):
                continue
            links = [
                {"name": title, "url": page.removesuffix("README.md")}
                for entry in pages for title, page in entry.items()
            ]
            if name in SMALL_GROUPS:
                more["topics"] += links
            else:
                groups.append({"name": name, "topics": links})
    return groups + [more]


def on_env(env, config, files):
    groups = topic_groups(config.nav)
    env.globals.update(
        path_steps=path_steps(),
        labs=labs(),
        topic_groups=groups,
        topic_count=sum(len(group["topics"]) for group in groups),
    )
    if not env.globals["path_steps"] or not env.globals["labs"]:
        raise SystemExit("The home page found no steps or labs. Did a table change?")


def on_page_markdown(markdown, page, config, files):
    match = STEP_PAGE.fullmatch(page.file.src_uri)
    if not match:
        return None
    current, steps = match[1], path_steps()
    bar = "".join(
        f'<span data-step="{s["number"]}"{" aria-current=step" if s["number"] == current else ""}>'
        f'<a href="../{s["url"].split("/")[1]}/" title="{html.escape(s["task"])}"><span>{s["number"]}</span> {s["name"]}</a></span>'
        for s in steps
    )
    title, body = markdown.split("\n", 1)
    return (
        f'{title}\n\n<nav class="path-bar" aria-label="Steps of the learning path">{bar}</nav>\n{body}\n\n'
        f'<p class="path-done"><button type="button" class="home-btn home-btn--primary" data-done="{current}" hidden>'
        f"Mark step {current} as done</button></p>\n"
    )
