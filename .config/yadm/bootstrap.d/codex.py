# Keep project trust local and set only the global Codex approval preferences.
import re
import tomllib
from pathlib import Path

path = Path.home() / ".codex/config.toml"
path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
original = path.read_text() if path.exists() else ""
settings = tomllib.loads(original)
updated = original
for key, value in {"approval_policy": "on-request", "approvals_reviewer": "auto_review"}.items():
    if settings.get(key) == value:
        continue
    if key in settings:
        pattern = rf"""^([ \t]*{key}[ \t]*=[ \t]*)(?:"[^"\n]*"|'[^'\n]*')"""
        updated = re.sub(pattern, rf'\g<1>"{value}"', updated, count=1, flags=re.M)
    else:
        updated = f'{key} = "{value}"\n' + updated
    settings[key] = value

if updated != original:
    if tomllib.loads(updated) != settings:
        raise SystemExit(f"Cannot safely update Codex approval settings in {path}")
    path.touch(mode=0o600, exist_ok=True)
    path.write_text(updated)
