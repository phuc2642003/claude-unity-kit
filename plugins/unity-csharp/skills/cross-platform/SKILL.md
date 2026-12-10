---
name: cross-platform
description: iOS / Android rules for Unity C# - platform adapters instead of scattered #if, three-branch #if blocks, Editor-aware defines, serialized per-platform config, define-symbol sync, native flows (login, IAP, ads, ATT, notifications, store links, version check, restart), iOS App Review traps. Use whenever writing, editing or reviewing code with UNITY_IOS / UNITY_ANDROID, Application.platform, native SDKs or platform flows, or when changing Scripting Define Symbols.
---

# Cross-platform rules (iOS / Android)

One codebase, one main branch, builds and behaves correctly on both iOS and Android. No long-lived platform branch that
breaks the other platform on merge. These apply on top of `unity-csharp:unity-coding-standard`.

## Rules

- **R1 - Adapters, not scattered `#if`.** Gameplay and UI call a platform-neutral interface (`IStoreService`,
  `INotificationService`, ...) injected through DI. Platform `#if` lives only in thin adapters and in the one DI
  registration that picks them.
- **R2 - Three branches.** Every platform `#if` has `UNITY_ANDROID`, `UNITY_IOS` and `#else` (Editor/other, may be a
  logged no-op). An intentionally single-platform flow says why in a comment in the other branch.
- **R3 - Correct defines, Editor-aware.** Defines are case-sensitive (`Unity_IOS` is silently false). Native calls add
  `&& !UNITY_EDITOR`. Use `#if`, not `Application.platform`, around platform-only types: a runtime check still has to
  compile on the other platform.
- **R4 - Wrap `using` too; keep serialized config fields unwrapped.** An SDK `using` sits under the same `#if` as its
  code. Per-platform `[SerializeField]` fields always exist, so their data survives Build Target switches.
- **R5 - Shared symbols live outside `#if`.** Never delete or rename a variable, constant or method the other platform's
  branch still uses.
- **R6 - Never swap platform prefabs/components in a scene.** Use one shared manager, or keep both prefabs with each
  script a no-op on the other platform. A swap compiles fine and silently drops the other platform's feature on merge.
- **R7 - Define symbols stay in sync.** Feature defines exist on both platforms unless the difference is intentional and
  documented in the define matrix. A define enabled nowhere means dead code: enable it or delete the code.
- **R8 - Per-platform config is data.** Ad unit IDs, product IDs, store URLs, App Store ID, version keys live as
  `android*` / `ios*` pairs. Never hard-code a store URL in UI.
- **R9 - Text in platform branches is still a localization key**, with placeholder values passed as args.
- **R10 - Short-lived platform branches.** Merge back often; compile both Build Targets before merging.

## When to open a reference

| Situation | Read |
|---|---|
| Porting to a platform, or adding/changing a native flow (login, IAP, ads, ATT, notifications, rating, store link, version check, restart, deep link, haptics, FPS, file IO, lifecycle, build post-processing) | [references/flow-audit.md](references/flow-audit.md) |
| Writing a new platform adapter or per-platform config | [references/patterns.md](references/patterns.md) |
| Reviewing platform code, or unsure whether a construct is allowed | [references/anti-patterns.md](references/anti-patterns.md) |
| Changing Scripting Define Symbols (`ProjectSettings.asset`) | [references/define-matrix.md](references/define-matrix.md) |
| Preparing an iOS release, or touching login / IAP / accounts / tracking / app quit | [references/ios-app-review.md](references/ios-app-review.md) |

## Review checklist (platform-touching changes)

1. No new platform `#if` in callers; `#if` lives in adapters and their DI registration.
2. Every `#if` block has Android / iOS / `#else`, or a comment explaining the omission.
3. Define names correct; native calls guarded with `!UNITY_EDITOR`.
4. Nothing the other platform's branch uses was removed or renamed.
5. No platform prefab/component swapped in a scene.
6. Define-symbol diff checked against the project's define matrix.
7. New config has values for both platforms.
8. New user-facing text uses localization keys.
9. **Both Build Targets compile.** Say so explicitly if it was not checked.
10. Tested on a real device for each affected platform, or reported as not tested.
