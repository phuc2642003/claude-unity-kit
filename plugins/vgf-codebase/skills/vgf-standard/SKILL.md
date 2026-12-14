---
name: vgf-standard
description: Rules for C# built on V-GameFoundation - VContainer scopes, lifetimes, feature modules and installers, MVP screens with UIPopupBaseView and the screen manager, ISignalBus signals, assets loaded at boot through IGameAssets, BlueprintFlow CSV data. Use whenever writing, editing or reviewing C# in a project that contains Assets/V-GameFoundation.
---

# V-GameFoundation rules

These apply on top of `unity-csharp:unity-coding-standard`. The project's `CLAUDE.md` names its own scopes, base classes,
modules and folders.

## Dependencies: VContainer

Read [di.md](di.md) before adding a service, a registration, an installer or a scope.

- **Scopes follow the lifetime of the state.** Root (`ProjectContext`): infrastructure, immutable data built once, and the
  player's meta services (wallet, level, progress...), which read their save objects. Boot scope: boot steps only. A scene
  scope: what lives while that scene is open (its entry point, HUDs, one gameplay run).
- **Lifetime:** `Singleton` by default (one instance for its scope, shared by child scopes). `Transient` only for a new
  instance per resolve. **Never `Scoped`** in game code: a `Scoped` registration is built again in every child scope,
  which splits state and events.
- **One module, one facade, one interface**, declared in the same file. Its parts are `internal`, created by the facade,
  never registered. Each module registers itself in one `XxxInstaller : IInstaller` at the end of its service file; a scope
  lists installers, not registrations.
- Dependencies come through the constructor. No service locator or static resolve from any scope.
- A mock or swappable implementation is an interface plus a registered implementation (like `IUtcClock` /
  `SystemUtcClock`). A stand-in nobody needs yet is not written.

## UI: MVP

- A popup view derives from `UIPopupBaseView`; a screen view is a MonoBehaviour that only holds serialized references and
  display helpers.
- Logic, state and service calls live in the Presenter or a service.
- **A presenter injects the services it needs.** Presenters are created by the root `ScreenManager` and live for the app,
  so they can inject Root services only: that is why the player's meta services are in Root.
- Open screens through `IScreenManager` (`OpenScreen` / `OpenPopupOverLay<TPresenter>()`). **A Model carries only the
  arguments of one opening** (which item, a callback), never a service; a popup with no arguments has no Model.
- **A domain service never opens UI.** The code that owns "when" opens the popup (a scene-scope `XxxPopupHud` that
  watches a signal, or the presenter whose button was tapped). No opener classes that only hold a popup's dependencies:
  `ScreenManager` already guards a double open.

## Signals

- Cross-system communication uses `ISignalBus.Fire` with a signal type in the project's `Signals/` folder.
- **The owner of a moment fires it**, in its listeners' words (no owner-specific types when the listeners are in other
  modules). No bridge class that only turns one event into a signal; each listener looks up what it alone needs.

## Assets

- Load through `IGameAssets` (it keeps one handle per key). Never write an asset or sprite cache of your own.
- Show a sprite with the `SpriteLoading` helper (`assets.ShowSprite(address, show, keep)`): `keep: true` for screens
  that live for the app, `false` to let the scene release it.
- A content asset (a catalog ScriptableObject) is loaded at boot and injected as itself:
  `builder.RegisterBootAsset<T>(key)` in the module's installer, loaded by `BootAssetsStep`. No `*Provider` that holds an
  asset until it is loaded.
- If the project's V-GameFoundation copy lacks `SpriteLoading` or `BootAssets.cs`, ask before writing a substitute.

## Data: BlueprintFlow (CSV)

Read [blueprint.md](blueprint.md) before adding or changing a blueprint reader, record, CSV column or conversion.

## Logging

Use `LogService`, never `Debug.Log*`: see the `vgf-codebase:logging` skill.

## Review checklist (on top of the coding standard's)

1. No `Lifetime.Scoped`; each registration in the scope that matches its state's lifetime.
2. New registrations go in the module's installer; each registered type passes "Is it its own registration?"
   ([di.md](di.md)).
3. No locator, opener class, stateless wrapper, `*Provider` or signal bridge added.
4. Presenters inject; Models carry one opening's arguments; no domain service opens UI.
5. Assets through `IGameAssets` / `SpriteLoading` / `RegisterBootAsset`; no own cache.
