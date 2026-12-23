---
name: obsidian
description: Apply and refine personal vault conventions whenever a request, project instruction, or skill calls for the Obsidian connector (mcp__obsidian__*).
---

# Obsidian

## Directory structure

- Use lowercase kebab-case for vault note filenames. Keep the title inside the note in natural language.

- Project notes are kept in `projects/` + the relative path of the working directory in `~/code`; e.g. `~/code/owner/example` notes in `projects/owner/example/`
- The agents file and agent session notes are kept in the `llm-context` sub-directory; the root generally reserved for user-facing notes.

## Writing guide

- Do not write notes from the user's perspective. Try to keep LLM-generated text distinguishable from user written text.
- Put each independently runnable command in its own fenced code block for easy copying. Keep compound commands together.

## Learn from use

- When the user establishes or corrects a vault convention, update the relevant rule in this file or add one short rule. Tell the user what changed.
- If a pattern recurs across tasks, propose it to the user and wait for confirmation before saving it.
- Keep only non-obvious conventions that other skills don’t cover. Leave out private examples and one-off instructions.
