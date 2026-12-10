# Scripting Define matrix

Every project keeps its own copy of this table and updates it in the same PR that
changes Scripting Define Symbols (`ProjectSettings.asset` → `scriptingDefineSymbols`).

Legend: ✅ enabled · ❌ disabled · reason required in **Notes** for every ❌ or
any row where Android and iOS differ.

## Template

| Define | Android | iOS | Notes |
|--------|:-------:|:---:|-------|
| `FIREBASE` | ✅ | ✅ | |
| `REMOTE_CONFIG` | ✅ | ✅ | |
| `ADS` / `MAX` | ✅ | ✅ | |
| `ADJUST` | ✅ | ✅ | |
| `NOTIFICATION` | ✅ | ✅ | |
| `IAP` | ✅ | ✅ | |
| `UNITY_AUTHENTICATION` | ✅ | ✅ | |
| `LOGIN_GOOGLE_PLAY` | ✅ | ❌ | Android only (intentional) |
| `LOGIN_APPLE` | ❌ | ✅ | iOS only (intentional) |
| `LOGIN_FACEBOOK` | ✅ | ✅ | |
| `*_RELEASE` | ✅ | ✅ | Missing on one platform = a debug build ships to the store |
| `MOREMOUNTAINS_NICEVIBRATIONS_INSTALLED` | ✅ | ✅ | If Feel haptics are used |

## How to verify

1. Read both lines from `ProjectSettings/ProjectSettings.asset`:
   ```
   scriptingDefineSymbols:
     Android: ...
     iPhone: ...
   ```
2. Diff the two sets. Every difference must appear in the table with a reason.
3. For each feature define, grep the code for `#if <DEFINE>`. A define used in code
   but enabled on no platform means dead code (rule R7).
4. For each define enabled on a platform, confirm the SDK it guards is actually
   installed for that platform (otherwise the build fails).
