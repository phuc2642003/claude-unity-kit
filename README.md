# claude-unity-kit

Claude Code plugin marketplace with the team's workflow and coding standards for Unity projects.

| Plugin | Contents |
|---|---|
| `dev-workflow` | `/dev-workflow:feature-workflow <task>`: clarify → plan → approval → implement (delegating large decided work to the `implementer` subagent) → review. `/dev-workflow:bugfix <bug>`: expected vs actual → evidence → cause → fix at the owner → reproduction fails before, passes after. `/dev-workflow:update-kit <rule>`: move a rule into this kit. `/dev-workflow:session-handoff [focus]`: package the session into one prompt for a new session. Agent `dev-workflow:implementer`. |
| `unity-csharp` | Skill `unity-coding-standard`: design principles, Unity object rules, serialized data, lifecycle and async, state, size and shape, style, tests, review checklist. Skill `cross-platform`: iOS / Android rules (adapters, `#if` branches, defines, per-platform config, native flows, iOS App Review traps). |
| `vgf-codebase` | Skills `vgf-standard` (VContainer scopes, lifetimes and module installers, MVP screens, signals, boot-loaded assets, BlueprintFlow CSV) and `logging` (`LogService`). Depends on `unity-csharp`. |

## Install in a project

In a Claude Code session in the project:

```
/plugin marketplace add phuc2642003/claude-unity-kit
/plugin install dev-workflow@claude-unity-kit
/plugin install vgf-codebase@claude-unity-kit
```

`vgf-codebase` installs `unity-csharp` with it. A project that does not use V-GameFoundation installs `unity-csharp`
instead.

To have the whole team get them, commit this in the project's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "claude-unity-kit": {
      "source": { "source": "github", "repo": "phuc2642003/claude-unity-kit" }
    }
  },
  "enabledPlugins": {
    "dev-workflow@claude-unity-kit": true,
    "unity-csharp@claude-unity-kit": true,
    "vgf-codebase@claude-unity-kit": true
  }
}
```

## Upload as files (Claude "Upload a plugin")

The upload takes one plugin per archive, so the repo zip is rejected. Build one zip per plugin:

```powershell
powershell -ExecutionPolicy Bypass -File tools\package-plugins.ps1
```

Upload `dist\unity-csharp.zip`, `dist\vgf-codebase.zip` and `dist\dev-workflow.zip`. Upload `unity-csharp` too:
`vgf-codebase` depends on it.

## Project side

The plugins hold what is shared. Each project's `CLAUDE.md` keeps only its own facts: assemblies and folders, DI scopes,
base classes to extend, the feature docs folder, data paths, known oversize files.

## Changing a rule

From any project: `/dev-workflow:update-kit <rule>`. It picks the plugin, edits this clone (never the installed cache),
bumps the version, and commits and pushes after you approve the diff. Projects pick it up with
`/plugin marketplace update claude-unity-kit`.
