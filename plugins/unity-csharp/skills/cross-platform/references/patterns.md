# Standard patterns

Code follows `unity-csharp:unity-coding-standard`: services come from the project's DI container, not static locators,
and logging goes through the project's logger.

## 1. Service interface + implementation chosen in one place

```csharp
public interface IStoreService
{
    void OpenStorePage();
    void RequestReview(Action<bool> onDone);
}

// The DI registration is the only place that picks the platform.
private static void RegisterPlatformServices(IContainerBuilder builder)
{
#if UNITY_ANDROID && !UNITY_EDITOR
    builder.Register<IStoreService, AndroidStoreService>(Lifetime.Singleton);
#elif UNITY_IOS && !UNITY_EDITOR
    builder.Register<IStoreService, IosStoreService>(Lifetime.Singleton);
#else
    builder.Register<IStoreService, EditorStoreService>(Lifetime.Singleton);
#endif
}
```

- One implementation per file, with the **whole file** wrapped in its `#if`
  (`AndroidStoreService.cs` wrapped in `#if UNITY_ANDROID`).
- The Editor implementation lets you exercise the flow in the Editor without a device
  (log, fake success, or open a URL in the desktop browser).
- Callers take `IStoreService` in their constructor and never see a platform `#if`.

## 2. A complete three-branch block

```csharp
#if UNITY_ANDROID && !UNITY_EDITOR
    this.OpenAndroidStore();
#elif UNITY_IOS && !UNITY_EDITOR
    this.OpenIosStore();
#else
    this.logger.Log("OpenStorePage: not supported on this platform (editor stub).");
#endif
```

Intentionally single-platform:

```csharp
#if UNITY_ANDROID && !UNITY_EDITOR
    this.RequestPostNotificationsPermission();
#else
    // iOS: permission is requested through AuthorizationRequest in IosNotificationService.
#endif
```

## 3. Platform-only `using` and always-serialized config

```csharp
#if UNITY_IOS
using Unity.Notifications.iOS;
#endif

[SerializeField] private string androidRewardedUnitId;   // always serialized
[SerializeField] private string iosRewardedUnitId;       // always serialized
```

## 4. Per-platform config pairs

```csharp
[Serializable]
public struct PlatformString
{
    public string android;
    public string ios;

    public string Current =>
#if UNITY_IOS
        this.ios;
#else
        this.android;
#endif
}

[SerializeField] private PlatformString storeUrl;
[SerializeField] private PlatformString rewardedUnitId;
```

Values that change after release (store URL, minimum version) can come from
Remote Config, still keyed per platform (`android_build_version`, `ios_build_version`).

## 5. Gate the initialization order (ATT → SDKs)

On iOS, ad and attribution SDKs initialize (or end their first-session delay) only
**after** ATT has a result. On Android the gate opens immediately. Use one shared gate
service that every SDK waits on, instead of each SDK deciding on its own.

```csharp
public interface ITrackingConsentGate
{
    bool Resolved { get; }
    event Action OnResolved;
}

public sealed class TrackingConsentGate : ITrackingConsentGate
{
    public bool Resolved { get; private set; }
    public event Action OnResolved;

    public void MarkResolved()
    {
        if (this.Resolved)
        {
            return;
        }

        this.Resolved = true;
        this.OnResolved?.Invoke();
    }
}

// Each SDK service takes ITrackingConsentGate in its constructor.
private async UniTask InitializeAdsAsync()
{
    await UniTask.WaitUntil(() => this.consentGate.Resolved);
    MaxSdk.InitializeSdk();
}
```

The ATT requester calls `MarkResolved()` after the prompt is answered on iOS,
and immediately on Android/Editor.

## 6. Soft reload instead of restart/quit

iOS cannot relaunch itself and should not quit programmatically. Use one soft-reload
path for both platforms: save → dispose services and scopes → clear static state →
load the boot scene. Keep the Android relaunch (`Intent` + `killProcess`) only as an
optional fallback, never as the only implementation.
