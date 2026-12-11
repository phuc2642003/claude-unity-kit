---
name: bugfix
description: Diagnose and fix a bug - pin down expected versus actual behaviour, gather evidence, find the cause before changing code, fix it at its owner, and prove the fix with a reproduction that fails before and passes after.
argument-hint: <the bug: what happens, where, how to reproduce>
disable-model-invocation: true
---

Diagnose and fix **$ARGUMENTS** through the steps below, in order. Project specifics come from the project's
`CLAUDE.md`; load the installed coding standard skills (`unity-csharp:unity-coding-standard`, and
`vgf-codebase:vgf-standard` when the project uses V-GameFoundation) before changing code.

## 1. Expected versus actual

- Write down the expected behaviour, the actual behaviour, and where the expectation comes from (the feature doc, the
  design sheet, the user). The current code is evidence, not the source of the expectation: if nothing else says what is
  correct, ask the user.
- Record how to reproduce it (steps, data, platform). Not reproducing it yourself does not make the report wrong.

**Gate:** expected behaviour and its source are named.

## 2. Evidence

- Read the full error, stack trace and logs; check recent commits in the area (`git log` on the files).
- Follow the data across each boundary (data table → service → presenter → view) to find where it first goes wrong, then
  trace the bad value back to its origin.
- Find the closest flow that works and list every difference from the failing one.

## 3. Find the cause

- Each check changes one thing and says what it tells apart. Two things happening in order, or one good run, do not prove
  cause.
- Never name a cause from the symptom alone. If the evidence is not enough, list the remaining hypotheses and the next
  check that separates them, and ask the user if that check needs them (Play mode, a device, the Editor).
- Diagnosis only was asked: stop here and report the cause, its confidence and the fix direction.

**Gate:** the cause is supported by evidence, not guessed.

## 4. Plan and approve

- Fix the owner of the wrong behaviour. A null guard, special case or workaround around the symptom is not a fix; if the
  real fix needs a design change, say so.
- The plan names the cause, the files and changes, what else could be affected, and the check that reproduces the bug
  (an EditMode test where the logic allows it, otherwise exact manual steps for the user).
- A fix touching more than ~3 files or adding a class goes through plan mode and approval, as in `feature-workflow`. A
  small, obvious fix: state the cause and fix in two lines and proceed.

## 5. Fix and verify

- The reproduction fails before the fix and passes after it. A test that guards the fix must fail with the fix reverted.
- Check one neighbouring behaviour the fix could break.
- Remove temporary debug logs and instrumentation.
- **Three failed fix attempts for the same bug: stop.** Revisit the assumptions, report what was tried and what each
  attempt showed, and ask the user before a fourth attempt or a design change.

## 6. Report

Cause (with the evidence), fix (files, one line each), and each check as *ran + passed*, *ran + failed* or *not run
(why)*. Say what the user must still verify (Play mode, device). If the bug taught a rule that holds in other projects,
propose it with `/dev-workflow:update-kit`.
