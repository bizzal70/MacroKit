"""Writes OldBodies.lua: a short fingerprint of every macro body any earlier
MacroKit version gave each macro, read from Data.lua's git history.

MacroKit only brings a macro up to date when it knows it made it. A
character whose record was lost (an older save, a new PC) has MacroKit's
macros by name but no record, so they never improved. With these
fingerprints MacroKit can tell its own old text from a macro you wrote,
and takes back only its own.

Run from the repository (it needs the git history):  python tools/old_bodies.py
"""
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent

NAME_THEN_BODY = re.compile(
    r'(?:M\(\s*"(?P<m>[^"]+)"|name\s*=\s*"(?P<n>[^"]+)")'
    r'(?P<rest>.*?)'
    r'\[(?P<eq>=*)\[\n?(?P<body>.*?)\](?P=eq)\]',
    re.S,
)


def clean(body):
    return re.sub(r"\s+$", "", body.replace("\r", ""))


def fingerprint(text):
    # djb2, kept under 2^32; MacroKit computes the same in Lua.
    h = 5381
    for byte in text.encode("utf-8"):
        h = (h * 33 + byte) % 4294967296
    return h


def main():
    commits = subprocess.run(["git", "log", "--format=%h", "--", "Data.lua"], cwd=ROOT,
                             capture_output=True, text=True, check=True).stdout.split()
    seen = {}
    texts = [(ROOT / "Data.lua").read_text(encoding="utf-8")]   # this version, committed or not
    for commit in commits:
        texts.append(subprocess.run(["git", "show", f"{commit}:Data.lua"], cwd=ROOT,
                                    capture_output=True, text=True, encoding="utf-8", check=True).stdout)
    for text in texts:
        for match in NAME_THEN_BODY.finditer(text):
            name = match.group("m") or match.group("n")
            # The body must belong to this name: no other macro starts between.
            if re.search(r'M\(\s*"|name\s*=\s*"', match.group("rest")):
                continue
            seen.setdefault(name, set()).add(fingerprint(clean(match.group("body"))))
    lines = [
        "local _, ns = ...",
        "",
        "-- Written by tools/old_bodies.py from Data.lua's git history: a",
        "-- fingerprint of each body an earlier MacroKit gave each macro, so a",
        "-- macro of MacroKit's that lost its record is still known as MacroKit's",
        "-- (and brought up to date) while one you wrote is left alone.",
        "ns.OLD_BODIES = {",
    ]
    for name in sorted(seen):
        prints = ", ".join(str(p) for p in sorted(seen[name]))
        lines.append(f'    ["{name}"] = {{ {prints} }},')
    lines.append("}")
    (ROOT / "OldBodies.lua").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{len(seen)} macros, {sum(len(v) for v in seen.values())} bodies, from {len(commits)} commits")


if __name__ == "__main__":
    main()
