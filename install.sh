#!/usr/bin/env bash
# Install crisp-mode + lean-dev as plain personal skills, with the crisp-mode
# trigger hook. Use this when you do not want to install a plugin.
#
#   ./install.sh            install skills + hook
#   ./install.sh --no-hook  install skills only
#
# Idempotent: re-running overwrites the skill files and leaves one hook entry.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/plugins/crisp-lean"
CFG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
WANT_HOOK=1
[ "${1:-}" = "--no-hook" ] && WANT_HOOK=0

command -v python3 >/dev/null || { echo "error: python3 is required" >&2; exit 1; }

mkdir -p "$CFG/skills" "$CFG/hooks"
for skill in crisp-mode lean-dev; do
  rm -rf "$CFG/skills/$skill"
  cp -R "$SRC/skills/$skill" "$CFG/skills/$skill"
  echo "installed skill: $CFG/skills/$skill"
done

if [ "$WANT_HOOK" = 0 ]; then
  echo
  echo "Skills installed without the hook."
  echo "crisp-mode still works via /crisp-mode, but trigger phrases will not fire reliably."
  exit 0
fi

cp "$SRC/hooks/crisp-mode-trigger.py" "$CFG/hooks/crisp-mode-trigger.py"
chmod +x "$CFG/hooks/crisp-mode-trigger.py"
echo "installed hook:  $CFG/hooks/crisp-mode-trigger.py"

SETTINGS="$CFG/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
cp "$SETTINGS" "$SETTINGS.bak-crisp-lean"

CFG="$CFG" SETTINGS="$SETTINGS" python3 -I - <<'PYEOF'
import json, os, sys

settings = os.environ["SETTINGS"]
cfg = os.environ["CFG"]
command = 'python3 -I "%s/hooks/crisp-mode-trigger.py"' % cfg.replace(os.path.expanduser("~"), "$HOME", 1)

try:
    with open(settings) as handle:
        data = json.load(handle)
except (OSError, ValueError) as exc:
    sys.exit("error: %s is not valid JSON (%s). Nothing changed; your backup is at "
             "%s.bak-crisp-lean" % (settings, exc, settings))
if not isinstance(data, dict):
    sys.exit("error: %s does not hold a JSON object. Nothing changed." % settings)

entries = data.setdefault("hooks", {}).setdefault("UserPromptSubmit", [])
entries[:] = [e for e in entries if "crisp-mode-trigger.py" not in json.dumps(e)]
entries.append({"hooks": [{"type": "command", "command": command, "timeout": 5}]})

with open(settings, "w") as handle:
    json.dump(data, handle, indent=2)
print("registered hook in: " + settings)
print("backup written to:  " + settings + ".bak-crisp-lean")
PYEOF

echo
echo "Done. Start a new Claude Code session to load the skills and hook."
echo "Check with: /crisp-mode  and  /lean-dev"
