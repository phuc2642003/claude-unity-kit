---
name: unity-coding-standard
description: Coding standard for Unity C# - design principles, Unity object rules, file and method size, code style, comments, naming, tests, and the review checklist. Use whenever writing, editing or reviewing C# in a Unity project.
---

# Unity C# coding standard

Project specifics (assemblies, base classes, DI scopes, folders) are in the project's `CLAUDE.md`. If the project uses
V-GameFoundation, also follow `vgf-codebase:vgf-standard`. Code with `UNITY_IOS` / `UNITY_ANDROID`, native SDKs or
platform flows also follows `unity-csharp:cross-platform`.

## Design

- Look for an existing base class, service or pattern first and extend it. Do not write a parallel one.
- Fix the cause, not the symptom. If a fix needs a special case (`if (x is SomeType)`, a flag, a `switch` on a type), stop
  and ask whether the design should change instead.
- **Open for extension:** a new event / tab / skill / reward type is a new class (subclass or implementation), not a new
  branch in an existing `switch` or `if` chain.
- **Dependencies are injected** through the project's DI container and taken in the constructor. No new `static Instance`
  singletons, no `FindObjectOfType` / `GameObject.Find` / `transform.Find` to reach other objects.
- **Depend on interfaces where the implementation will change.** Mock or placeholder behaviour (mock screens, fake ads,
  cheat wallets) sits behind an interface registered in DI, so the real one replaces it with a registration change only.
- **UI is MVP.** The View MonoBehaviour only holds serialized references and display helpers. Logic, state and service
  calls live in the Presenter or a service.
- **Cross-system communication goes through events / signals**, not direct references between unrelated systems.
- **No balance numbers or content hard-coded in code.** They come from data tables or config assets. Game-wide visuals
  (element icons and the like) go in a global config, not on one prefab.
- Keep logic out of MonoBehaviours so it can be tested.

## Unity specifics

- Never use `?.` or `??` on `UnityEngine.Object` (serialized fields, components): it bypasses Unity's null check and hides
  missing Inspector wiring.
- Required references are required: validate them (`OnValidate`, or an error log with context) instead of silently
  skipping.
- Prefer building and editing prefabs in the Editor. An editor script that generates a prefab is a one-off tool: keep it
  short, and delete it once the prefab exists unless it must regenerate assets in bulk.

## Size and shape

- One class, one responsibility. A file growing past ~400 lines, or a class past ~25 methods, must be split before more is
  added to it.
- Methods short enough to read at once (~40 lines). Extract named helpers rather than nesting.
- One public type per file, file named after it (small private / nested helpers excepted).
- No dead code, commented-out code, or unused parameters left behind after a change.

## Code style

- `this.` on instance fields, `sealed` by default, `private readonly` where possible, braces on new lines.
- Comments explain *why* (a constraint, a trap, a decision), never restate *what* the next line does. No change-log
  comments ("added for X", "was Y before").
- Names say the intent: no `Helper`, `Manager2`, `Temp`, `Data2`, abbreviations, or mock names leaking into non-mock code.

## Tests

- Pure logic (services, rules, calculations) gets EditMode tests in the project's test assembly.
- A new data table or conversion gets a test that loads the real data file.

## Review checklist

Go through it for every diff before reporting work as done:

1. Extends an existing pattern; no parallel implementation, no type special case.
2. Dependencies injected and registered in the right scope; no singletons or `Find`.
3. View holds no logic; cross-system calls go through events / signals.
4. No hard-coded balance or content.
5. No `?.` / `??` on Unity objects; required references validated.
6. File, class and method sizes within limits; one public type per file.
7. Style, comments and names as above; no dead or commented-out code.
8. Tests for the pure logic.
9. Platform-specific code passes the `unity-csharp:cross-platform` checklist.
