---
name: session-handoff
description: Package the current session into one self-contained prompt the user can paste into a new session to continue the work - goal, decisions and why, current state, open items, next step, learned preferences and traps.
argument-hint: [what the next session should focus on]
disable-model-invocation: true
---

Write a handoff prompt for a new session that has none of this conversation. If **$ARGUMENTS** is given, the prompt is
centred on that; otherwise on the work still open.

## 1. Check the state first

Do not write the state from memory. Run `git status` / `git log -3` in every repository the session touched, and check
that files, branches, installs and pushes you are about to mention exist as described.

## 2. Write the prompt

In the language the user writes in. Sections, each kept short; drop a section that would be empty:

1. **Goal**: what the user is trying to achieve overall, in one or two sentences.
2. **Done**: what now exists and where (paths, repos, commits, branches, installed things). Say what was verified and
   what was not.
3. **Decisions**: each decision the user made or approved, with the reason. The next session must not re-open them.
4. **Open items**: uncommitted changes, unverified steps, questions waiting on the user, known problems. Each with what
   is left to do.
5. **Next step**: the first concrete thing the new session should do.
6. **Preferences and traps**: how the user wants to work, as learned here (corrections they made, things to ask
   before doing), and dead ends already hit with their fix ("X fails because Y; do Z").
7. **Read first**: the files or docs the new session should open before acting.

Rules:

- Self-contained: no "as discussed", "the plan above", or ids that only exist in this session.
- Do not repeat what `CLAUDE.md`, memory or a skill already says: name the file instead.
- Never include tokens, passwords, keys or other secrets, even if they appeared in the session.
- Facts, not narrative: no story of how the session went, only what the next one needs.

## 3. Deliver

Print the prompt in one fenced `text` block so it copies cleanly. If it is longer than about 80 lines, also write it to
a file in the project (e.g. `Docs/Handoff/<yyyy-MM-dd>-<topic>.md`) and give the path.
