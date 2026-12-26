"""Adds strings to both translation files.

Usage: python tool/l10n_add.py strings.json
strings.json: {"key": ["Ελληνικά {n}", "English {n}", {"n": "int"}]}
The third item (placeholder types) is optional; the default is String.
"""
import json, re, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent / "lib" / "l10n"
new = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
el = json.loads((root / "app_el.arb").read_text(encoding="utf-8"))
en = json.loads((root / "app_en.arb").read_text(encoding="utf-8"))
for key, (greek, english, *types) in new.items():
    el[key], en[key] = greek, english
    names = re.findall(r"\{(\w+)[,}]", english)
    if names:
        kinds = types[0] if types else {}
        el["@" + key] = {"placeholders": {n: {"type": kinds.get(n, "String")} for n in dict.fromkeys(names)}}
for name, data in (("app_el.arb", el), ("app_en.arb", en)):
    (root / name).write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
