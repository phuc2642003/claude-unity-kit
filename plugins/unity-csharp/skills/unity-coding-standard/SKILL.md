---
name: unity-coding-standard
description: Coding standard for Unity C# - design principles, Unity object rules, serialized data, lifecycle and async, state ownership, file and method size, code style, comments, naming, tests, and the review checklist. Use whenever writing, editing or reviewing C# in a Unity project.
---

# Unity C# coding standard

Project specifics (assemblies, base classes, DI scopes, folders) are in the project's `CLAUDE.md`. If the project uses
V-GameFoundation, also follow `vgf-codebase:vgf-standard`. Code with `UNITY_IOS` / `UNITY_ANDROID`, native SDKs or
platform flows also follows `unity-csharp:cross-platform`.

These rules apply to new and changed code. They are not a reason to reformat, rename or restructure untouched code;
problems found there are reported, not fixed in passing.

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
  An interface needs a real boundary (platform, SDK, storage, network, time, randomness, a test fake) or two
  implementations: no `IFoo` that only mirrors the one `Foo`. Capability checks (`x is IFoo`) are resolved in one place,
  not repeated across callers.
- **UI is MVP.** The View MonoBehaviour only holds serialized references and display helpers. Logic, state and service
  calls live in the Presenter or a service.
- **Cross-system communication goes through events / signals**, not direct references between unrelated systems.
- **React to events, do not poll.** No `Update` that copies state into UI or checks a value every frame when a change
  notification exists or can be added. A view renders the current state when shown, then refreshes on notification.
- **No balance numbers or content hard-coded in code.** They come from data tables or config assets. Game-wide visuals
  (element icons and the like) go in a global config, not on one prefab.
- **No runtime state in shared assets.** A ScriptableObject or material is shared by every object that references it;
  writing per-instance or per-run state into it leaks between objects and, in the Editor, into the asset file.
- Keep logic out of MonoBehaviours so it can be tested.

## Unity specifics

- Never use `?.` or `??` on `UnityEngine.Object` (serialized fields, components): it bypasses Unity's null check and hides
  missing Inspector wiring.
- Required references are required: validate them (`OnValidate`, or an error log with context) instead of silently
  skipping.
- Engine identifiers (tags, layers, animator parameters, shader properties, input actions) come from one owner: a
  constants class or ids / hashes cached once (`Animator.StringToHash`, `Shader.PropertyToID`). Do not retype the string
  at each call site: a typo fails silently at runtime.
- `UnityEditor` code lives in an `Editor` folder or assembly, or behind `#if UNITY_EDITOR`; runtime code never depends on
  it, or the player build breaks.
- **Hot paths** (per-frame ticks, pooled objects, lists refreshed often): no LINQ, closures, boxing or string building in
  the steady state. Call a change "optimised" only with a measurement; otherwise say it is expected to help.
- Prefer building and editing prefabs in the Editor. An editor script that generates a prefab is a one-off tool: keep it
  short, and delete it once the prefab exists unless it must regenerate assets in bulk.
- UI: wire an existing control that has no callback instead of adding a second one on top. A callback is registered in
  one place, either the Inspector or `AddListener`, never both.

## Serialized data

Prefabs, scenes, ScriptableObjects and save files store data by field name, enum value and GUID. Changing those is a data
change, not a refactor.

- **Serialized enums:** never reorder members or insert in the middle. Append at the end, or give every member an explicit
  value.
- **Renaming, retyping or deleting a serialized field** (`public` or `[SerializeField]`, including one declared on a base
  class) loses the stored values. Before doing it, find every prefab, variant, scene, asset and derived class that stores
  it, and say how the values are carried over. Never remove an existing `[FormerlySerializedAs]` or `[MovedFrom]`.
- Moving or renaming a script moves its `.meta` with it (through the Editor, or `git mv` of both). Never create, copy or
  regenerate a `.meta` / GUID by hand.
- Save keys, Addressable addresses, localisation keys and product ids are data contracts: changing one that has shipped
  needs a migration.

## Lifecycle, async and errors

- **Subscriptions are paired with the owner's lifecycle:** subscribe in `OnEnable` / bind / `Initialize`, unsubscribe in
  the matching `OnDisable` / unbind / `Dispose`. When a view is enabled again, refresh it once in case it missed events.
- **Every acquired resource has one owner that releases it exactly once:** Addressables handles, pooled instances, tweens,
  SDK sessions, cancellation sources.
- **Late callbacks are normal:** a callback, tween or awaited call can finish after the object was disabled, destroyed,
  returned to the pool or the scene changed. Cancel it with the owner's lifetime or check it before touching the object.
- Use the project's async model (UniTask, `Awaitable`, coroutines). Never block the main thread with `.Result`, `.Wait()`
  or `GetAwaiter().GetResult()`. `async void` only for a Unity message or UI event handler, and it catches and logs every
  exception. Fire-and-forget work has an owner that observes its failure.
- **Save important data at the moment it becomes final** (reward granted, purchase confirmed, chapter cleared), with
  `OnApplicationPause(true)` as a safety net. On mobile the OS kills a backgrounded app without calling
  `OnApplicationQuit` or `OnDestroy`.
- **No silently swallowed failure:** no empty `catch`, no catch-all that only returns a default. Catch only what this
  level can handle, log once with context where it is handled, otherwise let it propagate. An intentional ignore carries
  a one-line reason.
- **Fire-and-forget (`_ = RunAsync()`):** every statement that can throw, the argument and config checks at the top
  included, runs inside the method's `try`, or the failure disappears.
- **Release a handle before overwriting it:** a field holding a popup, subscription, loaded asset, tween or timer is
  released before it is reassigned or set to `null`. Otherwise the old one can never be closed and the next one stacks on
  top.

## State

- **One owner per piece of state.** No second copy that can drift (a cached count in a view, a duplicate flag in another
  service); others read it through the owner.
- Two independent conditions are two fields, not one flag that means both ("claimed" is not "seen").
- What the UI shows never decides an operation: granting a reward, spending currency or unlocking checks the owner's
  state, not a button's state or a label.
- **Check before charging.** Anything that costs the player (watching a rewarded ad, currency, a limited use, a cooldown)
  is checked for being applicable before the cost is taken, and the apply step checks again. Never show an ad and then
  reject the reward because there was nothing to give.
- **Time-based state uses the current time.** Every operation that can change state depending on time (events,
  cooldowns, timers, daily resets) receives the current time; it never reuses the time of the last update.
- Reset has a defined scope: replaying a chapter, reopening a screen or starting a new run clears exactly the state of
  that scope, no more and no less.

## Size and shape

- One class, one responsibility. A file growing past ~400 lines, or a class past ~25 methods, must be split before more is
  added to it.
- Methods short enough to read at once (~40 lines). Extract named helpers rather than nesting.
- One public type per file, file named after it (small private / nested helpers excepted).
- No dead code, commented-out code, debug logs or unused parameters left behind after a change. Code that looks unused may
  still be reached by serialization, reflection, Unity messages or the Inspector: check before deleting it.

## Code style

- `this.` on instance fields, `sealed` by default, `private readonly` where possible, braces on new lines.
- Comments explain *why* (a constraint, a trap, a decision), never restate *what* the next line does. No change-log
  comments ("added for X", "was Y before").
- A new non-trivial type gets one `<summary>` stating its responsibility and lifecycle (who creates it, when it is
  disposed, main-thread only or not). No comments on members whose name already says it.
- Names say the intent: no `Helper`, `Manager2`, `Temp`, `Data2`, abbreviations, or mock names leaking into non-mock code.
  Put the unit in the name when the type does not carry it (`durationSeconds`, `radiusMeters`).
- No boolean parameters that switch behaviour (`Load(path, false)`): use two intent-named methods or an options value.

## Tests

- Pure logic (services, rules, calculations) gets EditMode tests in the project's test assembly.
- A new data table or conversion gets a test that loads the real data file.

## Review checklist

Go through it for every diff before reporting work as done:

1. Extends an existing pattern; no parallel implementation, no type special case, no interface without a boundary.
2. Dependencies injected and registered in the right scope; no singletons or `Find`.
3. View holds no logic; cross-system calls go through events / signals; no `Update` polling of state.
4. No hard-coded balance, content or engine identifier strings; no runtime state written into shared assets.
5. No `?.` / `??` on Unity objects; required references validated; no `UnityEditor` in runtime code.
6. Serialized enums not reordered; renamed or removed serialized fields have their stored data accounted for; `.meta`
   moved with its file.
7. Every subscription and acquired resource released by its owner; late callbacks handled; no main-thread blocking;
   important data saved when it becomes final.
8. No swallowed exceptions, including in fire-and-forget calls; handles released before being overwritten.
9. Each piece of state has one owner; costs to the player are checked before they are taken; time-based state gets the
   current time.
10. File, class and method sizes within limits; one public type per file; no hot-path allocations added.
11. Style, comments and names as above; no dead or commented-out code.
12. Tests for the pure logic.
13. Platform-specific code passes the `unity-csharp:cross-platform` checklist.
