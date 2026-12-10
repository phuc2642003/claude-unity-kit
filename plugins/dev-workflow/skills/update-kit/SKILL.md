---
name: update-kit
description: Move a rule, convention or workflow lesson learned while working in a project into the claude-unity-kit plugins (the right plugin's skill), then commit and push after the user approves the diff.
argument-hint: <the rule or lesson to add or change>
disable-model-invocation: true
---

Put **$ARGUMENTS** where it belongs, so every project using the kit gets it.

## 1. Find the clone

The kit's local clone path is in the user-level `~/.claude/CLAUDE.md`. If it is not there, ask the user for it. Never edit
the installed plugin cache under `~/.claude/plugins`: it is overwritten on update.

Run `git pull` in the clone first.

## 2. Decide where the rule goes

| The rule is about | Goes to |
|---|---|
| How work is run: clarify, plan, approval, delegation, review | `plugins/dev-workflow` (`feature-workflow`, `implementer`) |
| Unity C# in any project: design, Unity objects, size, style, tests | `plugins/unity-csharp/skills/unity-coding-standard` |
| V-GameFoundation: VContainer, screens, signals, BlueprintFlow, LogService | `plugins/vgf-codebase` (`vgf-standard`, `blueprint.md`, `logging`) |
| Only this project: its paths, classes, scopes, data | The project's `CLAUDE.md`, not the kit |

- A rule that names a project's own class or path is project-only. Generalise it ("the session scope", "the feature
  docs folder") or keep it in the project's `CLAUDE.md`.
- If the rule changes or contradicts an existing one, edit that rule in place; do not add a second one.
- If it is unclear which row applies, ask the user.

## 3. Edit

- Write it in the style of the target skill: short imperative bullets, the *why* when it is not obvious.
- If the rule belongs in a review checklist, add it there too.
- Bump `version` in that plugin's `.claude-plugin/plugin.json`: patch for a wording fix, minor for a new or changed rule.

## 4. Approve, commit, push

- Show the user the diff and wait for OK.
- Commit with a message naming the plugin and the rule, then push. The clone's git config already selects the GitHub
  account; if a sign-in window appears, the user signs in.
- Tell the user to run `/plugin marketplace update claude-unity-kit` (and `/reload-plugins`) to use it here.
