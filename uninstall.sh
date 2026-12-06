#!/usr/bin/env bash
# Remove crisp-mode + lean-dev and the trigger hook installed by install.sh.
set -euo pipefail
CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

rm -rf "$CFG/skills/crisp-mode" "$CFG/skills/lean-dev"
rm -f "$CFG/hooks/crisp-mode-trigger.py"
echo "removed skills and hook script"

SETTINGS="$CFG/settings.json"
if [ -f "$SETTINGS" ]; then
  SETTINGS="$SETTINGS" python3 -I - <<'PYEOF'
import json, os, sys
path = os.environ["SETTINGS"]
try:
    with open(path) as handle:
        data = json.load(handle)
except (OSError, ValueError):
    sys.exit("left %s alone: not valid JSON" % path)
hooks = data.get("hooks", {})
entries = hooks.get("UserPromptSubmit", [])
kept = [e for e in entries if "crisp-mode-trigger.py" not in json.dumps(e)]
if len(kept) == len(entries):
    print("no hook entry found in %s" % path)
else:
    if kept:
        hooks["UserPromptSubmit"] = kept
    else:
        hooks.pop("UserPromptSubmit", None)
    if not hooks:
        data.pop("hooks", None)
    with open(path, "w") as handle:
        json.dump(data, handle, indent=2)
    print("removed hook entry from %s" % path)
PYEOF
fi
echo "Done. Other settings were left untouched."
