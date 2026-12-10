# Flow audit — what to check when adding or porting a platform

Go through every row when porting a project to a new platform, or when adding/changing
any of these flows. For each row, confirm both platforms have a working implementation
(or a documented reason why not) behind a shared API (see [patterns.md](patterns.md)).

| # | Flow | Android | iOS | Common pitfalls |
|---|------|---------|-----|-----------------|
| 1 | Sign-in / account linking | Google Play Games | Sign in with Apple (required if other social logins exist), Game Center | Login define enabled on the wrong platform |
| 2 | IAP + receipt validation | Google Play Billing | StoreKit | Validator for one platform only; missing **Restore Purchases** button on iOS |
| 3 | Ads | Android ad units | iOS ad units | Ad SDK initialized **before** the ATT prompt resolves |
| 4 | ATT / consent / privacy | — (GDPR/UMP) | ATT + `NSUserTrackingUsageDescription` | Missing plist string → crash/rejection; SDK reads IDFA before the user answers |
| 5 | Attribution / analytics | Adjust / Firebase | same as Android + wait for ATT | Analytics define missing on iOS → nothing tracked |
| 6 | Local / push notifications | Channels, `POST_NOTIFICATIONS` (API 33+) | `AuthorizationRequest`, category/thread, badge | Implemented for one platform only; prefab swapped in scene |
| 7 | App rating | In-App Review API | `Device.RequestStoreReview()` (quota-limited, not guaranteed to show) | Fallback hard-codes the Google Play URL |
| 8 | Open store page / forced update | Play Store URL | `itms-apps://apps.apple.com/app/id<id>` | Update button opens the wrong store |
| 9 | Version check | `versionCode` (int) | `CFBundleShortVersionString` (string) | Comparing the wrong type; separate Remote Config key per platform |
| 10 | Restart / quit app | Relaunch via Intent is possible | **No** relaunch; avoid `Application.Quit` | Use a soft reload (reset state + reload scene) on both |
| 11 | Account deletion | Recommended | **Required** if the app lets users create accounts | Missing delete button → rejection |
| 12 | Deep links | Intent filters / App Links | URL schemes / Associated Domains | Missing Player Settings / entitlements config |
| 13 | Haptics / vibration | Vibrator | Taptic (Core Haptics) | Haptics library define missing on one platform |
| 14 | Performance | `targetFrameRate`, RAM threshold | ProMotion 120 Hz, different RAM threshold, `vSyncCount = 0` | Tuning iOS thresholds breaks Android |
| 15 | File IO / StreamingAssets | Must use `UnityWebRequest` (inside the APK) | Direct file read works | File-reading code tested on one platform only |
| 16 | Safe area / notch | Display cutout | Notch, Dynamic Island, home indicator | UI only tested on one platform |
| 17 | App lifecycle | `OnApplicationPause` | `OnApplicationPause` + `OnApplicationFocus` (iOS kills background apps aggressively) | Saving only in `OnApplicationQuit` → data loss on iOS |
| 18 | Build post-processing | `AndroidManifest`, gradle templates | `Info.plist`, entitlements, capabilities via `PostProcessBuild` | Manual Xcode edits lost on the next build |

## How to audit a codebase quickly

1. List every platform conditional:
   `#if .*(UNITY_IOS|UNITY_ANDROID)` and `Application.platform` / `RuntimePlatform`.
   For each hit, check it has all three branches (rule R2).
2. Search for hard-coded store references: `play.google.com`, `apps.apple.com`,
   `market://`, `itms-apps://`.
3. Search for native-only APIs used outside adapters: `AndroidJavaClass`,
   `AndroidJavaObject`, `DllImport("__Internal")`, `Application.Quit`.
4. Grep scenes (`*.unity`) for GUIDs of platform-specific prefabs
   (`Android*Manager`, `Ios*Manager`) and confirm none was swapped (rule R6).
5. Compare Scripting Define Symbols per platform against
   [define-matrix.md](define-matrix.md).
6. For each flow in the table above that the project uses, confirm both platforms
   are implemented and configured.
