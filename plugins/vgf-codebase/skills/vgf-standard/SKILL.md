---
name: vgf-standard
description: Rules for C# built on V-GameFoundation - VContainer registration, MVP screens with UIPopupBaseView and the screen manager, ISignalBus signals, BlueprintFlow CSV data. Use whenever writing, editing or reviewing C# in a project that contains Assets/V-GameFoundation.
---

# V-GameFoundation rules

These apply on top of `unity-csharp:unity-coding-standard`. The project's `CLAUDE.md` names its own scopes, base classes
and folders.

## Dependencies: VContainer

- Register in the right scope (the boot scope for app-wide services, the session / scene scopes for the rest) and take
  dependencies in the constructor.
- A mock or placeholder is an interface plus a registered implementation (like `IRewardedAds` / `NoRewardedAds`).

## UI: MVP

- A popup view derives from `UIPopupBaseView`; a screen view is a MonoBehaviour that only holds serialized references and
  display helpers.
- Logic, state and service calls live in the Presenter or a service.
- Open screens through the screen manager (`IScreenManager`: `OpenScreen` / `OpenPopupOverLay`) with a Model.

## Signals

- Cross-system communication uses `ISignalBus.Fire` with a signal type in the project's `Signals/` folder.

## Data: BlueprintFlow (CSV)

Read [blueprint.md](blueprint.md) before adding or changing a blueprint reader, record, CSV column or conversion.

## Logging

Use `LogService`, never `Debug.Log*`: see the `vgf-codebase:logging` skill.
