"""Checks that docs/decisions.md is consistent: index, order, status and links."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
TEXT = (ROOT / "docs/decisions.md").read_text(encoding="utf-8")


def anchor(heading):
    """Same rule as GitHub: lower case, drop punctuation, spaces to hyphens."""
    kept = "".join(c for c in heading.lower() if c.isalnum() or c in " -_")
    return kept.replace(" ", "-")


adrs = {}
for part in re.split(r"^(?=## ADR-\d{3} )", TEXT, flags=re.M)[1:]:
    heading = part.splitlines()[0][3:]
    status = re.search(r"^- \*\*Estado:\*\* (.+)$", part, re.M)
    date = re.search(r"^- \*\*Data:\*\* (\d{4}-\d\d-\d\d)", part, re.M)
    adrs[heading[4:7]] = (
        anchor(heading),
        status and status[1].strip(),
        date and date[1],
    )

index = {
    number: (link, status.strip(), date)
    for number, link, status, date in re.findall(
        r"^\| \[(\d{3})\]\(#([^)]+)\) \|.*\| ([^|]+) \| (\d{4}-\d\d-\d\d) \|$", TEXT, re.M
    )
}

problems = []
if [int(n) for n in adrs] != list(range(1, len(adrs) + 1)):
    problems.append(f"numbers are not in sequence: {', '.join(adrs)}")
for number in sorted(adrs.keys() | index.keys()):
    if number not in index:
        problems.append(f"ADR-{number} is missing from the index")
    elif number not in adrs:
        problems.append(f"ADR-{number} is in the index but does not exist")
    else:
        for name, written, listed in zip(
            ("link", "status", "date"), adrs[number], index[number]
        ):
            if written != listed:
                problems.append(f"ADR-{number} {name}: '{written}' but index has '{listed}'")

anchors = {a[0] for a in adrs.values()}
for file in [ROOT / "CLAUDE.md", ROOT / "README.md", *(ROOT / "docs").rglob("*.md")]:
    for link in re.findall(r"\(\S*#(adr-\d{3}[^)\s]*)\)", file.read_text(encoding="utf-8")):
        if link not in anchors:
            problems.append(f"{file.relative_to(ROOT).as_posix()}: broken link #{link}")

print("\n".join(problems) or f"OK: {len(adrs)} ADRs")
sys.exit(bool(problems))
