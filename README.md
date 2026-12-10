# claude-unity-kit

Claude Code plugin marketplace with the team's workflow and coding standards for Unity projects.

| Plugin | Contents |
|---|---|
| `dev-workflow` | `/dev-workflow:feature-workflow <task>`: clarify → plan → approval → implement (delegating large decided work to the `implementer` subagent) → review. Agent `dev-workflow:implementer`. |
| `unity-csharp` | Skill `unity-coding-standard`: design principles, Unity object rules, size and shape, style, tests, review checklist. |
| `vgf-codebase` | Skills `vgf-standard` (VContainer, MVP screens, signals, BlueprintFlow CSV) and `logging` (`LogService`). Depends on `unity-csharp`. |

## Install in a project

In a Claude Code session in the project:

```
/plugin marketplace add <git URL of this repo>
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
      "source": { "source": "git", "url": "<git URL of this repo>" }
    }
  },
  "enabledPlugins": {
    "dev-workflow@claude-unity-kit": true,
    "unity-csharp@claude-unity-kit": true,
    "vgf-codebase@claude-unity-kit": true
  }
}
```

## Project side

The plugins hold what is shared. Each project's `CLAUDE.md` keeps only its own facts: assemblies and folders, DI scopes,
base classes to extend, the feature docs folder, data paths, known oversize files.

## Changing a rule

Edit the skill here, bump `version` in the plugin's `.claude-plugin/plugin.json`, push. Projects pick it up with
`/plugin marketplace update claude-unity-kit`.
