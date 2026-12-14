# Dependency injection: scopes, modules, registrations

V-GameFoundation uses VContainer. The project's `CLAUDE.md` names its scopes and modules; the examples below use a
neutral "Inventory" module.

## Scopes and lifetimes

| Scope | Lives | Holds |
|---|---|---|
| Root (`ProjectContext`) | The app | Infrastructure (assets, audio, save, screens, signal bus, config), immutable data built once (catalogs, tables, settings), the player's meta services |
| Boot (loading scene) | Boot | Boot steps (`IBootStep`) |
| A scene scope | While the scene is open | Its entry point, HUDs, presenters' scene-side helpers, one gameplay run |

- **The scope decides how long an object lives; the lifetime only decides whether child scopes share it.** VContainer's
  `Singleton` is one instance for its own scope, shared by its children: not a global `static Instance`.
- `Singleton` by default. `Transient` for what must be new on each resolve.
- **No `Scoped` in game code.** Registered in a parent, `Scoped` gives each child scope that resolves it its own copy:
  two wallets, two `Changed` events, a stale copy overwriting the save. Something needed once per scene is registered in
  that scene's scope. (The framework's own per-scope `SignalBus` is the one legitimate `Scoped` case.) Guard it with an
  EditMode test that fails on `Lifetime.Scoped` in the game's scripts.
- Use the narrowest scope whose lifetime matches the state; immutable data goes in Root.

## The player's meta services live in Root

- Presenters are created by the root `ScreenManager` and cached for the app, so a meta service they need must be in Root.
- A reboot (account change, cloud restore, debug load) reloads the save objects (`ILocalData`) **into the same
  instances** and fires `UserDataLoadedSignal`. A service that reads its save object stays valid; anything it keeps in
  memory from the save is refreshed on that signal.
- Nothing reads the save before the boot has loaded it (a Root entry point starts before that).
- Only what really belongs to one session (a pending run to launch) may stay in a narrower scope.

## A module: one facade, one interface, one installer

```csharp
// InventoryService.cs: the interface first, the service under it, the installer last.
public interface IInventoryService
{
    event Action Changed;            // one event for the whole module
    int Count(string itemId);
    bool TryUpgrade(string itemId);  // a part's members are on the module's interface
}

public sealed class InventoryService : IInventoryService
{
    private readonly InventoryUpgrades upgrades;  // internal part: own file if long, no interface, not registered

    public InventoryService(LocalInventoryData data, IWallet wallet)
    {
        this.upgrades = new InventoryUpgrades(data, wallet);
    }

    public bool TryUpgrade(string itemId) => this.upgrades.TryUpgrade(itemId);
}

public sealed class InventoryInstaller : IInstaller
{
    public void Install(IContainerBuilder builder)
    {
        builder.Register<InventoryService>(Lifetime.Singleton).As<IInventoryService>();
        builder.Register<InventoryItemHandler>(Lifetime.Singleton).As<IItemHandler>(); // extension point it implements
    }
}

// The scope: infrastructure directly, then one line per module.
new InventoryInstaller().Install(builder);
```

- Consumers and the registration use the interface only. It is the module's public face and the seam for test fakes:
  this is the boundary the coding standard asks an interface to have.
- Parts are `internal`, created by the facade, never registered, never exposed (no `inventory.Upgrades` property); the
  facade's interface forwards their members. Split a part into its own file for readability, not into its own service.
- Every module gets an installer, even a one-line one. Infrastructure (clocks, config, scene flow) is registered
  directly in the scope.
- Trap: `using VContainer;` and `using UnityEngine.Scripting;` both bring a `PreserveAttribute`; drop the
  `UnityEngine.Scripting` using (Unity's linker keeps any attribute named `PreserveAttribute`).

## Is it its own registration?

Ask it for every type a module touches, in this order, and state the answer in the plan:

1. **State or lifecycle?** (`IStartable`, `ITickable`, `IDisposable`, signal subscriptions.) No → a domain type, a
   static function, or created by its owner. Not registered.
2. **Who uses it?** One owner only → an `internal` part of that owner, created by it.
3. **Several modules share its state, it has another lifetime, it is swappable (clock, ads, mock data), it is an
   extension point, or it needs something only the scope has** → its own registration.
4. **Does it repeat a capability that exists already?** → merge into that one.
5. **Does it do two jobs?** → split it first, then ask 1–4 for each job.
6. **Which side of a shared service is it on?** A part another service calls back (through an extension point) and a
   part that calls that service cannot be one class: the container would need each to build the other.

## Extension points

| Role | Owns |
|---|---|
| **Collector** (the module that asks) | The interface, its base class, the variant data types, the class that gathers the collection |
| **Provider** (the module whose state answers) | One implementation per variant, registered **in its own installer** |

- Dependencies point from provider to collector: the collector never knows its providers, and a new variant adds no
  `switch` case.
- The collector lives in the scope of every provider or below (a collection gathers from the resolving scope and its
  parents).
- Prefer an EditMode test that every variant type has exactly one implementation, over a failure at first use.

## Variants choose once

- A variant (a game mode, a platform) is chosen once, where it is known, and installs its own registrations (an
  `IInstaller` it exposes). Nothing downstream tests the variant's type, and composition has no `if (x is SomeVariant)`.
- A variant missing a required registration fails when the scope builds, not as a silent "do nothing" default.

## Delete on sight

Each of these exists only because a service is in the wrong scope or a part is public:

| Shape | Instead |
|---|---|
| A service locator / static resolve (`XxxServices.TryResolve`) | Constructor injection |
| An opener class that holds a popup's dependencies and opens it | The presenter injects; callers open through `IScreenManager` |
| A Model carrying services | Presenter constructor injection |
| A wrapper with no state over another service | Its rule moves to the code that owns the moment it applies |
| A part registered or with its own interface | `internal` part, forwarded by the module's interface |
| A `*Provider` holding loaded data until ready | `RegisterBootAsset<T>`, or immutable data built once in Root |
| A bridge that only turns one event into a signal | The owner fires the signal |

## Names

| Suffix | Role |
|---|---|
| `XxxService` + `IXxxService` | A module's facade |
| `XxxInstaller` | A module's registrations |
| `XxxHandler` | An implementation of an extension point (e.g. an item handler) |
| `XxxPopupHud` | Scene-scope object that watches something and decides when its popup opens |
| `XxxPresenter` / view | Screen / popup MVP |

Rename a legacy name when a change touches its file, not in a sweep.

## Time-driven values are read, not ticked

A value that grows with the clock (regeneration, idle storage, daily resets) is computed from an `IUtcClock` when it is
read, settled from the saved last time. Its event fires for things that happen (spend, claim, purchase), never for
time passing; a view that shows it re-reads on its own beat. No ticker turns time into events. Settle explicitly only
right before the growth rule changes, so the time before keeps the old rule.
