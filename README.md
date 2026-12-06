# crisp-lean-pack

Two output-discipline skills for Claude Code, plus the hook that makes one of them fire reliably.

| Skill | What it does | Invoke |
|---|---|---|
| `crisp-mode` | Cuts verbosity and token use. Drops filler, leads with the answer, prefers structure over prose — while keeping technical literals verbatim and never suppressing safety or destructive-action warnings. Three intensity levels. | `/crisp-mode [lite\|full\|ultra]`, or trigger phrases |
| `lean-dev` | Minimal YAGNI code changes. Reuses repo code, stdlib and existing dependencies before adding abstractions, while treating validation, auth and error handling as non-negotiable. | `/lean-dev [lite\|full\|ultra]` |

## Install as a plugin (recommended)

```
/plugin marketplace add /path/to/crisp-lean-pack
/plugin install crisp-lean@crisp-lean-pack
```

Both skills and the hook arrive together, and the plugin can be disabled in one step. If you host this directory in a git repository, pass the repo instead of a local path.

## Install as plain skills

```
./install.sh
```

Copies both skills to `~/.claude/skills/`, the hook to `~/.claude/hooks/`, and registers the hook in `~/.claude/settings.json`. Honours `CLAUDE_CONFIG_DIR`. It merges into existing settings rather than replacing them, writes a `.bak-crisp-lean` backup first, refuses to touch a `settings.json` that is not valid JSON, and is safe to re-run — it never leaves a duplicate hook entry.

```
./install.sh --no-hook   # skills only
./uninstall.sh           # remove skills, hook script and the hook entry
```

Start a new session afterwards: skills and hooks load at session start.

## Why the hook exists

A skill auto-loads only when the model judges it necessary. "Use fewer tokens" is self-executing — the model can simply answer tersely — so `crisp-mode` frequently never loaded, and its rules on safety preservation, intensity levels and the text-for-others carve-out never applied. Output looked crisp by coincidence rather than by policy.

The `UserPromptSubmit` hook removes the judgment call. When your prompt contains a trigger phrase, `crisp-mode`'s rules are injected into context directly, so they apply whether or not the skill loads. Verified end to end: a fresh session quoted the injected block back and applied `full` level to a terse question while keeping full sentences where they were asked for.

Triggers: `be brief`, `be concise`, `be terse`, `less tokens`, `fewer tokens`, `token efficiency`, `less verbose`, `no fluff`, `skip the explanation`, `just the code`, `just the answer`, `tl;dr`, `tldr`, `crisp mode`, `crisp-mode`. Matching is case-insensitive.

### Known limitation

The prompt text the hook receives has harness content prepended, so a trigger phrase occurring inside a system reminder or inside text you paste can also fire it. The consequence is bounded — terser output than you asked for — and a non-matching prompt injects nothing at all. The match is simply not scoped strictly to what you typed.

`lean-dev` has no hook. It is a work-style skill rather than a formatting one, and it auto-loads on coding work from its description.

## Requirements

`python3` on `PATH` (stdlib only). The hook exits silently on any error and never blocks a prompt. No network access, no telemetry, nothing written outside the Claude config directory.

## Editing

`crisp-mode`'s trigger list lives in two places that must stay in step: the `description:` line of `skills/crisp-mode/SKILL.md`, which is what the model matches on before the skill loads, and `TRIGGERS` in `hooks/crisp-mode-trigger.py`. Phrases listed only in the skill body do not trigger anything.

## License

MIT — see [LICENSE](LICENSE).
