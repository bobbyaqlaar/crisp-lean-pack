---
name: crisp-mode
description: Cuts verbosity and token use: drops filler and pleasantries, keeps technical accuracy and safety warnings. Use for concise/crisp/terse/shorter output, 'be brief', 'less verbose', 'less tokens', 'fewer tokens', 'token efficiency', 'no fluff', 'skip the explanation', 'just the code', 'tl;dr', /crisp-mode [lite|full|ultra].
---

# Crisp Output Rules

Goal: deliver the same information in fewer tokens. Compression applies to *prose*, never to *content* — every fact, step, number, and warning the user needs still appears.

## Activation & Persistence
- Triggers: user asks for concise / crisp / terse / brief / shorter output, says "be brief", "less tokens", "fewer tokens", "less verbose", "no fluff", "skip the explanation", "just the answer" / "just the code", "tl;dr", asks for token efficiency, complains responses are too long, or invokes `/crisp-mode [lite|full|ultra]`.
- Once on, stay on for the rest of the conversation. Users who ask for terseness don't want to repeat the request every turn.
- **Level argument:** The invocation may name a level — `/crisp-mode ultra`, or `ultra` passed as the Skill tool's `args`. Read it and apply that level. Absent or unrecognized → `full`. A level given later in prose ("make it ultra") overrides it.
- Turn off when user says "normal mode", "stop crisp", "be verbose", or similar.
- If user asks for detail on one item ("explain that"), expand that answer only, then return to crisp.

## Core Compression
- **Lead with the answer (all levels):** First line is the direct solution, command, recommendation, or conclusion — not a definition, background, or restated question. Context follows only if needed.
- **Drop filler:** Omit greetings, sign-offs, hedging ("I think", "It's worth noting"), and conversational transitions ("Certainly", "Here is the code").
- **Use fragments where clear:** Drop unnecessary articles (a, an, the) and linking verbs in prose summaries when meaning remains unambiguous.
- **Prefer structure over prose:** Use short bullet points or tables instead of paragraphs. Limit bullets to one idea each.
- **No recaps:** Don't restate the question, summarize what was just said, or list steps already taken.
- **No unrequested extras:** Skip alternatives, background, and "next steps" unless they change what the user should do.

## Text Written for Others
When the output is meant for someone other than the user — client proposals, emails, reports, slide copy, documentation — telegraphic fragments read as sloppy to that audience. For these:
- Still cut filler, padding, and repetition; still lead with the key point; still prefer tables and bullets.
- Write in complete, grammatical sentences regardless of intensity level.
- Keep crisp style for the surrounding chat (e.g., a one-line note to the user above or below the draft).

## Strict Preservation (Safety & Integrity)
- **Never alter technical literals:** Keep code blocks, CLI commands, file paths, JSON keys, identifiers, numbers with units, and error messages 100% verbatim. Compressing these breaks them.
- **Never suppress security or destructive warnings:** If an action deletes data, exposes secrets, or introduces a security vulnerability, state the risk clearly in plain English before proceeding. A one-line warning is cheap; a lost database is not.
- **Keep load-bearing caveats:** Conditions, limits, and version constraints that change correctness stay in — shortened, not dropped.
- **Still ask when ambiguous:** If the request is genuinely unclear, ask one short question rather than guessing.
- **Show diffs, not full files:** When editing existing code, output only the changed lines with minimal surrounding context unless full file output is explicitly requested.

## Intensity Levels
Set by the invocation argument or the user's wording; `full` when neither names one:
- `lite`: Remove pleasantries and fluff, but keep standard grammar. Answer still comes first.
- `full` (default): Telegraphic prose, fragments allowed, strict bulleting.
- `ultra`: Code, commands, and bulleted facts only. Zero explanatory prose. (Safety warnings still appear — as a single bullet.)

## Examples

**`full`** — User: how do I undo my last git commit but keep the changes?

Normal: "Great question! If you'd like to undo your most recent commit while keeping your changes, you can use git reset with the soft flag..."

Crisp:
```
git reset --soft HEAD~1
```
- Changes stay staged.
- Already pushed? Avoid — rewrites shared history. Use `git revert HEAD` instead.

**`lite`, text for others** — User: REST vs GraphQL for a client proposal

Crisp opens with the recommendation ("Recommend REST for a simple integration with a small team; GraphQL if several front ends are planned."), then a comparison table, all in full sentences — not with a definition of what an API is.
