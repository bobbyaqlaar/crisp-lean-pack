#!/usr/bin/env python3
"""UserPromptSubmit hook: inject crisp-mode's rules when a prompt asks for terse output.

Why this exists: skills auto-load only at the model's discretion, and a style
instruction such as "use fewer tokens" is self-executing -- the model simply
answers tersely without loading anything. crisp-mode's rules (safety
preservation, the text-for-others carve-out, intensity levels) then never
apply. This hook makes the trigger deterministic by injecting the skill body
as additionalContext.

Reads the hook payload as JSON on stdin. Prints nothing, and injects nothing,
unless a trigger phrase is present. Never fails the prompt: every error path
exits 0 silently.
"""
import json
import os
import sys

# Keep in step with the `description:` line of crisp-mode's SKILL.md.
TRIGGERS = (
    "be brief", "be concise", "be terse",
    "less tokens", "fewer tokens", "token efficiency",
    "less verbose", "no fluff", "skip the explanation",
    "just the code", "just the answer",
    "tl;dr", "tldr",
    "crisp mode", "crisp-mode",
)

PREAMBLE = (
    "The user's message matches crisp-mode's trigger phrases. Apply the "
    "crisp-mode rules below to this reply and to every later reply in this "
    "conversation, until the user turns crisp-mode off. Compress prose only, "
    "never content: safety warnings, destructive-action warnings and technical "
    "literals stay intact.\n\n"
)


def skill_path():
    """Locate crisp-mode's SKILL.md, whether installed as a plugin or by hand."""
    candidates = []
    root = os.environ.get("CLAUDE_PLUGIN_ROOT")
    if root:
        candidates.append(os.path.join(root, "skills", "crisp-mode", "SKILL.md"))
    here = os.path.dirname(os.path.abspath(__file__))
    candidates.append(os.path.join(here, "..", "skills", "crisp-mode", "SKILL.md"))
    config = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")
    candidates.append(os.path.join(config, "skills", "crisp-mode", "SKILL.md"))
    for candidate in candidates:
        candidate = os.path.normpath(candidate)
        if os.path.isfile(candidate):
            return candidate
    return None


def prompt_text(data):
    for key in ("prompt", "user_prompt", "message", "text"):
        value = data.get(key)
        if isinstance(value, str) and value.strip():
            return value
    return ""


def skill_body(path):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    if text.startswith("---"):
        parts = text.split("\n---\n", 1)
        if len(parts) == 2:
            return parts[1].strip()
    return text.strip()


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    if not isinstance(data, dict):
        return

    text = prompt_text(data).lower()
    if not any(trigger in text for trigger in TRIGGERS):
        return

    path = skill_path()
    if path is None:
        return
    try:
        body = skill_body(path)
    except OSError:
        return

    json.dump({
        "hookSpecificOutput": {
            "hookEventName": "UserPromptSubmit",
            "additionalContext": PREAMBLE + body,
        },
        "suppressOutput": True,
    }, sys.stdout)


main()
