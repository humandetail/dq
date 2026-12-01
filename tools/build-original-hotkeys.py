"""Extract command and research hotkeys for the shipped skill descriptions."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
skills = json.loads((ROOT / "src/game/m2/skill-descriptions.json").read_text())
hotkeys = {}
for name in ("units_commonabilitystrings.txt", "units_itemabilitystrings.txt", "units_campaignabilitystrings.txt"):
    text = (ROOT / "reference/map-6.25" / name).read_text()
    for match in re.finditer(r"^\[([^\]]+)\]\n(.*?)(?=^\[|\Z)", text, re.M | re.S):
        if match[1] not in skills:
            continue
        fields = dict(line.split("=", 1) for line in match[2].splitlines() if "=" in line)
        keys = {key: fields[field].strip('"').lower()
                for key, field in (("cast", "Hotkey"), ("learn", "Researchhotkey"))
                if re.fullmatch("[A-Za-z]", fields.get(field, "").strip('"'))}
        if keys:
            hotkeys[match[1]] = keys
output = ROOT / "src/game/m2/original-hotkeys.json"
output.write_text("{\n" + ",\n".join(
    f"  {json.dumps(key)}: {json.dumps(value)}" for key, value in sorted(hotkeys.items())
) + "\n}\n")
print(f"Extracted {len(hotkeys)} original skill hotkeys")
