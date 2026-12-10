# Anti-patterns (forbidden)

Each item names the rule it breaks (see [../SKILL.md](../SKILL.md)).

## Scattered platform `#if` in UI/gameplay (R1)

```csharp
// ❌ Inside a popup
public void OnUpdate()
{
#if UNITY_ANDROID
    Application.OpenURL("https://play.google.com/store/apps/details?id=" + Application.identifier);
#endif
}

// ✅
public void OnUpdate() => this.storeService.OpenStorePage();   // IStoreService injected
```

## Missing branches (R2)

```csharp
// ❌ iOS gets nothing, and nobody knows whether that is intended
#if UNITY_ANDROID
    ScheduleDailyReward();
#endif
```

## Wrong define spelling / native call in Editor (R3)

```csharp
// ❌ Unity_IOS is never defined → the block is silently dead
#if Unity_IOS
    SetupAppleLogin();
#endif

// ❌ Runs in the Editor when Build Target = Android → JNI exception
#if UNITY_ANDROID
    new AndroidJavaClass("com.unity3d.player.UnityPlayer");
#endif
```

## Runtime check with platform-only types (R3)

```csharp
// ❌ Does not compile for iOS: AndroidJavaClass is Android-only at compile time
if (Application.platform == RuntimePlatform.Android)
    new AndroidJavaClass("...");
```

## Platform config fields wrapped in `#if` (R4)

```csharp
// ❌ Serialized values are lost after switching Build Target and saving the asset
#if UNITY_IOS
[SerializeField] string iosStoreUrl;
#endif
```

## Removing a symbol the other branch uses (R5)

```csharp
// ❌ Edited for iOS but removed the constant Android still uses → Android fails to compile
const int lowMemoryThresholdMbForIos = 3072;
#if UNITY_ANDROID
Application.targetFrameRate = SystemInfo.systemMemorySize <= lowMemoryThresholdMb ? 30 : 60;
#endif

// ✅
const int lowMemoryThresholdMbAndroid = 4096;
const int lowMemoryThresholdMbIos = 3072;
```

## Swapping platform prefabs in a scene (R6)

❌ On the iOS branch, `Launch.unity` had `AndroidNotificationManager.prefab` replaced
with `IosNotificationManager.prefab`. Merging back silently removes Android notifications.
Nothing fails to compile; only a scene-GUID check or a device test catches it.

✅ One `NotificationManager` with platform adapters, or both prefabs in the scene.

## Define enabled on one platform only, or on none (R7)

- ❌ `FIREBASE`, `MAX`, `ADJUST`, `*_RELEASE` on Android but not iOS → analytics, ads and
  release behavior are missing from the iOS build.
- ❌ A whole module behind `#if NOTIFICATION` while `NOTIFICATION` is enabled nowhere →
  dead code that looks finished.

## Hard-coded store references (R8)

❌ `"https://play.google.com/store/apps/details?id="` or `"apps.apple.com/..."` in UI code.

## Raw text in platform popups (R9)

```csharp
// ❌
Message = "Please restart the game to apply changes"
// ✅ localization key (+ args if the entry has placeholders)
Message = "popup_restart_required"
```

## `Application.Quit()` as a primary flow on iOS

❌ "Load successful, press OK to quit" → Apple discourages programmatic quit and may
reject the app. ✅ Soft reload (see [patterns.md](patterns.md) §6).

## Long-lived platform branch (R10)

❌ An iOS branch that merges `dev` in but never builds Android. Every shared-code edit
there is an unverified Android change.
