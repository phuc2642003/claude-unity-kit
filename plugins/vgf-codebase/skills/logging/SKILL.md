---
name: logging
description: Logging rule for V-GameFoundation projects. Use whenever writing or editing C# that logs a message, warning, error or exception. Always use LogService, never UnityEngine.Debug.Log*.
---

# Logging: always `LogService`

In any game C# (runtime and Editor code), never call `Debug.Log`, `Debug.LogWarning`, `Debug.LogError` or
`Debug.LogException`. Use `LogService`.

```csharp
using VGameFoundation.Scripts.Utilities.LogService;

LogService.Log("message");                    // only prints when DEV_LOG is defined
LogService.LogWarning("message", context);    // context (UnityEngine.Object) is optional: pings it in the Console
LogService.LogError("message", context);
LogService.Exception(exception);              // replaces Debug.LogException
LogService.Exception(exception, "message");
```

- `Log` is compiled out unless the `DEV_LOG` scripting define is set. Warnings and errors always print.
- Pass `this` or the relevant asset as `context` when the old call did, so the Console line stays clickable.
- A new assembly (`.asmdef`) must reference `VContainerGameFoundation`, where `LogService` lives.
- Add the `using` above to every file that logs.
- Other `Debug` APIs (`DrawLine`, `Assert`, ...) are not covered by this rule.
- `LogService` source: `Assets/V-GameFoundation/Scripts/Utilities/DebugLog/LogService.cs`.
