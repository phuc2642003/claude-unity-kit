# iOS App Review rejection traps

Check before every iOS submission, and whenever a change touches login, IAP, accounts,
tracking, or app exit.

| Trigger in the app | Requirement | Where to check |
|--------------------|-------------|----------------|
| Any third-party / social login (Google, Facebook, …) | Offer **Sign in with Apple** as an equivalent option | Login popup, `LOGIN_APPLE` define |
| Non-consumable IAP or subscriptions | Visible **Restore Purchases** button | Shop / Settings |
| Users can create an account | **In-app account deletion** (not just "contact support") | Settings / account popup |
| IDFA used (ads, attribution, Facebook) | Request **ATT**, include `NSUserTrackingUsageDescription` in `Info.plist`, do not read IDFA before the answer | ATT requester, `PostProcessBuild`, SDK init order |
| "Restart required" flows | Do **not** quit programmatically (`Application.Quit`); use a soft reload or guide the user | Load/restore save, account switch |
| Store links / ratings | Use App Store links and `RequestStoreReview`; no Google Play references | Rate popup, update popup, settings links |
| UI copy and screenshots | No mention of Android, Google Play or other platforms | Localization, store assets |
| Local notifications | Ask permission in context, not on first frame; respect denial | Notification manager |
| Loot boxes / gacha | Show drop odds before purchase | Gacha UI |
| Privacy | Privacy Manifest (`PrivacyInfo.xcprivacy`) covers SDKs and required-reason APIs | Xcode project, SDK versions |

Keep `Info.plist` and entitlement changes in a `PostProcessBuild` script, never as
manual Xcode edits (they are lost on the next Unity build).
