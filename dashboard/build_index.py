#!/usr/bin/env python3
"""Build the Chief dashboard from thread state files.

Reads the top block of every threads/*/THREAD.md and writes:
  - threads/INDEX.md      (read it in Gitea or GitHub)
  - run/www/index.html    (served on the home network by serve.py)

Standard library only. Safe to run as often as you like.
"""
from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import pathlib
import sys

STATUS_ORDER = ["waiting-on-owner", "waiting-on-agent", "active", "parked", "done"]
STATUS_LABEL = {
    "waiting-on-owner": "Waiting on you",
    "waiting-on-agent": "Waiting on an agent",
    "active": "Active",
    "parked": "Parked",
    "done": "Done",
}


def parse_front_matter(text: str) -> dict[str, str]:
    """Parse the simple `key: value` block between the first two `---` lines."""
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    out: dict[str, str] = {}
    for line in lines[1:]:
        if line.strip() == "---":
            break
        if ":" not in line or line.lstrip().startswith("#"):
            continue
        key, _, value = line.partition(":")
        value = value.strip()
        # Drop a trailing comment, but only one set off by whitespace.
        if "  #" in value:
            value = value.split("  #", 1)[0].strip()
        elif value.startswith("#"):
            value = ""
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "'\"":
            value = value[1:-1]
        out[key.strip()] = value
    return out


def load_threads(threads_dir: pathlib.Path) -> tuple[list[dict], list[str]]:
    threads, problems = [], []
    for state in sorted(threads_dir.glob("*/THREAD.md")):
        folder = state.parent.name
        if folder.startswith("_"):
            continue
        try:
            meta = parse_front_matter(state.read_text(encoding="utf-8"))
        except OSError as exc:
            problems.append(f"{folder}: could not read THREAD.md ({exc})")
            continue
        if not meta:
            problems.append(f"{folder}: THREAD.md has no top block")
            continue
        meta.setdefault("id", folder)
        meta.setdefault("title", folder)
        meta["folder"] = folder
        status = meta.get("status", "").strip() or "active"
        if status not in STATUS_ORDER:
            problems.append(f"{folder}: unknown status '{status}', shown as active")
            status = "active"
        meta["status"] = status
        try:
            meta["_priority"] = int(meta.get("priority", "2") or 2)
        except ValueError:
            meta["_priority"] = 2
        try:
            meta["_updated"] = dt.date.fromisoformat(meta.get("updated", ""))
        except ValueError:
            meta["_updated"] = dt.date(1970, 1, 1)
            problems.append(f"{folder}: 'updated' is not a date (YYYY-MM-DD)")
        threads.append(meta)
    return threads, problems


def sort_key(thread: dict):
    status = thread["status"]
    rank = STATUS_ORDER.index(status)
    if status == "waiting-on-owner":
        # By priority, then oldest first so nothing sits forgotten.
        return (rank, thread["_priority"], thread["_updated"].toordinal())
    # Least recently updated first: stale work floats up.
    return (rank, thread["_updated"].toordinal(), thread["_priority"])


def age_days(thread: dict, today: dt.date) -> str:
    if thread["_updated"].year == 1970:
        return "unknown"
    days = (today - thread["_updated"]).days
    if days <= 0:
        return "today"
    return "1 day ago" if days == 1 else f"{days} days ago"


def read_status_notes(status_dir: pathlib.Path) -> list[str]:
    notes = []
    if not status_dir.is_dir():
        return notes
    for path in sorted(status_dir.glob("*.txt")):
        try:
            text = path.read_text(encoding="utf-8").strip()
        except OSError:
            continue
        if text:
            notes.append(f"{path.stem}: {text.splitlines()[-1]}")
    return notes


def read_sessions(status_dir: pathlib.Path) -> list[dict]:
    """Best effort: a JSON array written by the container from `claude agents --json`."""
    path = status_dir / "agents.json"
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return []
    return [row for row in data if isinstance(row, dict)] if isinstance(data, list) else []


def md_cell(value: str) -> str:
    return (value or "").replace("|", "\\|").replace("\n", " ").strip() or "-"


def render_markdown(threads, problems, notes, sessions, today, now) -> str:
    out = ["# Threads", "", f"Generated {now}. Do not edit; this file is overwritten.", ""]
    if not threads:
        out += ["No threads yet. Ask Chief to open one.", ""]
    for status in STATUS_ORDER:
        rows = [t for t in threads if t["status"] == status]
        if not rows:
            continue
        out += [f"## {STATUS_LABEL[status]}", ""]
        out += ["| Thread | Next step | Waiting on you | Priority | Updated |", "| --- | --- | --- | --- | --- |"]
        for t in rows:
            link = f"[{md_cell(t['title'])}]({t['folder']}/THREAD.md)"
            out.append(
                f"| {link} | {md_cell(t.get('next_step', ''))} | {md_cell(t.get('waiting_on_owner', ''))} "
                f"| {t['_priority']} | {age_days(t, today)} |"
            )
        out.append("")
    if sessions:
        out += ["## Running sessions", "", "| Name | State | Waiting for | Folder |", "| --- | --- | --- | --- |"]
        for s in sessions:
            out.append(
                f"| {md_cell(str(s.get('name', '')))} | {md_cell(str(s.get('state', '')))} "
                f"| {md_cell(str(s.get('waitingFor', '')))} | {md_cell(str(s.get('cwd', '')))} |"
            )
        out.append("")
    if notes:
        out += ["## System", ""] + [f"- {n}" for n in notes] + [""]
    if problems:
        out += ["## Problems with thread files", ""] + [f"- {p}" for p in problems] + [""]
    return "\n".join(out)


CSS = """
:root { color-scheme: light dark; --fg:#1b1b1a; --muted:#666; --bg:#fbfaf7; --card:#fff; --line:#ddd; --warn:#a15c00; }
@media (prefers-color-scheme: dark) { :root { --fg:#ecebe6; --muted:#a3a29b; --bg:#1c1c1a; --card:#262624; --line:#3a3a37; --warn:#e5a84b; } }
* { box-sizing: border-box; }
body { margin:0; padding:16px; font:16px/1.5 system-ui, sans-serif; color:var(--fg); background:var(--bg); }
main { max-width:760px; margin:0 auto; }
h1 { font-size:22px; font-weight:600; margin:0 0 2px; }
h2 { font-size:16px; font-weight:600; margin:28px 0 8px; }
.meta, .sub { color:var(--muted); font-size:13px; }
.card { background:var(--card); border:1px solid var(--line); border-radius:12px; padding:12px 14px; margin:8px 0; }
.title { font-weight:600; }
.row { margin-top:6px; }
.label { color:var(--muted); font-size:12px; text-transform:none; display:block; }
.wait { color:var(--warn); }
ul { padding-left:20px; margin:8px 0; }
"""


def render_html(threads, problems, notes, sessions, today, now) -> str:
    e = html.escape
    parts = [
        "<!doctype html><html lang='en'><head><meta charset='utf-8'>",
        "<meta name='viewport' content='width=device-width, initial-scale=1'>",
        "<meta http-equiv='refresh' content='120'>",
        f"<title>Chief threads</title><style>{CSS}</style></head><body><main>",
        f"<h1>Chief threads</h1><div class='meta'>Generated {e(now)}</div>",
    ]
    if not threads:
        parts.append("<p>No threads yet. Ask Chief to open one.</p>")
    for status in STATUS_ORDER:
        rows = [t for t in threads if t["status"] == status]
        if not rows:
            continue
        parts.append(f"<h2>{e(STATUS_LABEL[status])} ({len(rows)})</h2>")
        for t in rows:
            parts.append("<div class='card'>")
            parts.append(f"<div class='title'>{e(t['title'])}</div>")
            parts.append(
                f"<div class='sub'>{e(t.get('kind', ''))} &middot; priority {t['_priority']} "
                f"&middot; updated {e(age_days(t, today))} &middot; {e(t['folder'])}</div>"
            )
            if t.get("waiting_on_owner"):
                parts.append(f"<div class='row wait'><span class='label'>Waiting on you</span>{e(t['waiting_on_owner'])}</div>")
            if t.get("next_step"):
                parts.append(f"<div class='row'><span class='label'>Next step</span>{e(t['next_step'])}</div>")
            parts.append("</div>")
    if sessions:
        parts.append("<h2>Running sessions</h2>")
        for s in sessions:
            parts.append(
                "<div class='card'><div class='title'>%s</div><div class='sub'>%s &middot; %s</div>%s</div>"
                % (
                    e(str(s.get("name", ""))),
                    e(str(s.get("state", ""))),
                    e(str(s.get("cwd", ""))),
                    f"<div class='row wait'>{e(str(s.get('waitingFor')))}</div>" if s.get("waitingFor") else "",
                )
            )
    if notes:
        parts.append("<h2>System</h2><ul>" + "".join(f"<li>{e(n)}</li>" for n in notes) + "</ul>")
    if problems:
        parts.append("<h2>Problems with thread files</h2><ul>" + "".join(f"<li>{e(p)}</li>" for p in problems) + "</ul>")
    parts.append("</main></body></html>")
    return "".join(parts)


def write_if_changed(path: pathlib.Path, content: str, ignore_line_prefix: str | None = None) -> bool:
    """Write only when the content differs, ignoring the timestamp line, to keep git quiet."""
    def strip(text: str) -> str:
        if not ignore_line_prefix:
            return text
        return "\n".join(l for l in text.splitlines() if not l.startswith(ignore_line_prefix))
    try:
        if strip(path.read_text(encoding="utf-8")) == strip(content):
            return False
    except OSError:
        pass
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(content, encoding="utf-8")
    tmp.replace(path)
    return True


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--threads", default="threads", type=pathlib.Path)
    ap.add_argument("--status-dir", default="run/status", type=pathlib.Path)
    ap.add_argument("--out-md", default=None, type=pathlib.Path, help="default: <threads>/INDEX.md")
    ap.add_argument("--out-html", default="run/www/index.html", type=pathlib.Path)
    args = ap.parse_args()

    if not args.threads.is_dir():
        print(f"threads folder not found: {args.threads}", file=sys.stderr)
        return 1
    today = dt.date.today()
    now = dt.datetime.now().astimezone().strftime("%Y-%m-%d %H:%M %Z")
    threads, problems = load_threads(args.threads)
    threads.sort(key=sort_key)
    notes = read_status_notes(args.status_dir)
    sessions = read_sessions(args.status_dir)

    out_md = args.out_md or (args.threads / "INDEX.md")
    # System notes and sessions change constantly; keep them out of the committed file.
    write_if_changed(out_md, render_markdown(threads, problems, [], [], today, now) + "\n", "Generated ")
    write_if_changed(args.out_html, render_html(threads, problems, notes, sessions, today, now))
    return 0


if __name__ == "__main__":
    sys.exit(main())
