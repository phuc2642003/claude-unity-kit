---
name: feature-workflow
description: Run a feature or a large change through the team workflow - clarify with the user, write a plan, wait for approval, implement (delegating large decided work to the implementer subagent), review against the coding standard.
argument-hint: <what to build or change>
disable-model-invocation: true
---

Run **$ARGUMENTS** through the steps below, in order. Each step has a gate: do not start the next step before the gate is
met. Project specifics (feature docs folder, assemblies, base classes, DI scopes) come from the project's `CLAUDE.md`.
The coding standard comes from the installed standard skills (`unity-csharp:unity-coding-standard`, and
`vgf-codebase:vgf-standard` when the project uses V-GameFoundation): load them before step 2.

## 1. Clarify

- Read the feature doc for this area (the docs folder named in `CLAUDE.md`, e.g. `Docs/<Feature>.md`) and the code it
  touches. Look for an existing base class, service or pattern to extend.
- Ask the user every question whose answer changes the design: scope, edge cases, data source (CSV / sheet column or
  config asset), UI flow, what "done" means. Use AskUserQuestion, with your recommendation as the first option.
- Do not ask what the code, the docs or a sensible default already answer: state the default instead.

**Gate:** no open question changes the design.

## 2. Plan

- Switch to plan mode (`EnterPlanMode`) before writing the plan, so nothing is edited until the user approves it.
- Present the plan with `ExitPlanMode` and wait for the approval. Do not edit any file, start an `implementer` or run a
  changing command before it.
- Once approved, write the plan into the feature doc (create it if missing).

The plan names:

- new classes and interfaces, and the existing ones extended (base class, service, pattern);
- who owns what, the DI scope each one is registered in, and how they communicate (signals, events);
- data: blueprint tables / columns to add, and the sheet / column / values the user must add to the source sheet;
- prefab / scene / Inspector work, and who does it (main session or the user in the Editor);
- the work split (step 3) and the tests to add.

If the change needs a special case (`if (x is SomeType)`, a flag, a `switch` on a type), raise it as a design question in
the plan instead of planning the special case.

**Gate:** the user approves the plan in plan mode. Revise and present again until they do. A small change (under ~3
files, no new class) can skip the feature doc, but not plan mode or the approval.

## 3. Size the work and decide who does it

Split the plan into pieces and decide each one:

| Piece | Who |
|---|---|
| Small: under ~3 files / ~100 lines | Main session. The brief and the review cost more than the change. |
| Large (~5+ files or ~300+ lines, or understanding it needs 10+ files) **and** decided (classes, owners, DI scope, data flow approved; an existing class to copy the shape from; checkable by compile / tests / a checklist) | `implementer` subagent |
| Design, base classes, cross-system integration points (new extension interfaces, run / save wiring), bugs with an unknown cause, refactors whose split is not decided, exploratory or mock UI, prefab / scene / Inspector wiring | Main session, always |
| UI | Main session by default. Delegate only large pure presentation logic with tests, View + Presenter code when the user builds the prefab (fix the View's field list first), or several screens following one existing pattern (one `implementer` per screen). |

- A mixed piece is split: delegate the pure code (data / domain / service / tests), keep design, integration and prefab
  work.
- Several `implementer` runs in parallel only when they touch no common file.
- Tell the user the split in one or two lines before starting.

**Brief for each `implementer` run:** the plan doc path, the files it may create or change, the class to copy the shape
from, what done means (compiles, which tests pass, the checklist), and what it must not touch.

## 4. Implement

Typical order: data / domain / service / tests (often delegated) → integration points (main) → UI (main).

- Stay inside the approved plan. A decision the plan does not cover (new class, different scope, new CSV column, special
  case): stop and ask the user.
- Ask again even after approval, unless the plan named that exact item: deleting files or data, a change that breaks
  serialized data or a save format, a public API change, a destructive git command, widening the scope. "Continue" keeps
  the approved scope; it never widens it.
- Leave the user's uncommitted changes alone. No cleanup, renames or reformatting bundled into the change.
- Follow the coding standard skills while writing, not only at review.
- Do not commit unless the user asks.

## 5. Review and close

- Read every diff, the subagent's included, against the coding standard skills and the plan. Fix what does not match.
  Every hunk belongs to the approved work; a subagent's report is not evidence, its diff is.
- Run `/simplify` and fix what it finds.
- Update the feature doc so it describes the behaviour as built.
- If the work taught a rule that would hold in other projects (a trap, a convention the user corrected), propose adding it
  to the kit with `/dev-workflow:update-kit`.
- Report: what changed (files, one line each), what differs from the plan and why, what is not verified (compile, tests,
  Play mode, Inspector wiring), and what the user still has to do (sheet columns, prefab wiring, I2 terms).
- Each check in the report is *ran + passed*, *ran + failed* or *not run (why)*, with its evidence:
  - "Tests pass" needs the runner output with the number of tests run; zero tests run is not a pass.
  - "Compiles" needs Unity's compile result; reading the code is not compiling it.
  - A timeout or abort is not a result. Never change a test's expectation to make it pass.
  - "Already broken before" needs it failing on the unchanged code.
