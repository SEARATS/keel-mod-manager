# keel-mod-manager

[Keel](https://github.com/SEARATS/sp-rats-keel)'s page for the Mods menu of Sea Power: what each mod needs, load order, profiles, updates.

| | |
|---|---|
| **Questions** | [R.A.T.S. Discord](https://discord.gg/CzuHd4f8Yf): help, bug reports, ideas; the first place to ask |
| **Get it** | comes with Keel, nothing to install; it does not run without Keel |
| **DLL** | `SeaPowerKeel.ModManager.dll`, one of [Keel's parts](https://github.com/SEARATS/sp-rats-keel/blob/main/docs/keel-parts.md) |
| **Switch it off** | *Normal menu* on the page, or Options > Keel, *Use Keel's mod manager* |
| **Source** | R.A.T.S. Source License, see [LICENSE](LICENSE) |

## What it does

- Shows whether each mod runs, what it needs, its version, last update and size
- *Sort* and *Fix all* put needed mods above the mods that need them; both show first what they would do, *Undo* takes it back
- Shows what a profile switches on and off before it is loaded, and renames profiles
- Everything it does: [The Mods menu](https://github.com/SEARATS/sp-rats-keel/blob/main/docs/features.md#the-mods-menu)

Keel itself keeps the mod list whole, starts with a profile and gets missing mods. That works without this part.

## Building

- Needs the .NET SDK from `global.json` and PowerShell 7, no game and no Keel source
- It knows Keel only through [keel-contract](https://github.com/SEARATS/keel-contract), a submodule under `external/`

```
git submodule update --init
pwsh tools/run-tests.ps1
pwsh tools/style-check.ps1
```

## Layout

| Path | What |
|---|---|
| `src/ModManagerPart.cs` | What Keel starts |
| `src/ModsMenuPage.cs` | Puts the page into the game's menu and takes it out again |
| `src/ModsView*.cs`, `src/ModsLook.cs` | Draw the page |
| `src/IModsGame.cs`, `src/GameMods.cs` | All the page knows of the game |
| `src/ModOrder.cs`, `src/ProfileChange.cs` | The rules for order, needs and profiles |
| `tests/` | Unit tests, with a stand-in for Keel (`FakeHost.cs`) |
