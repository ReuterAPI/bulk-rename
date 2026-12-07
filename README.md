# Bulk Rename — Roblox Studio plugin

[![ci](https://github.com/ReuterAPI/bulk-rename/actions/workflows/ci.yml/badge.svg)](https://github.com/ReuterAPI/bulk-rename/actions/workflows/ci.yml)

Renames every selected instance in one action: prefix, suffix, find/replace, and
optional sequencing with zero-padding.

Studio's rename dialog handles one instance at a time. Renaming sixty parts by hand
is where an afternoon goes.

## What it does

| Field | Effect on `Part` |
|---|---|
| Prefix `Prop_` | `Prop_Part` |
| Suffix `_v2` | `Part_v2` |
| Find `Part` → `Wall` | `Wall` |
| Sequence ON, start 1, padding 3, separator `_` | `Wall_001`, `Wall_002`, … |

Everything applies to the current selection, in selection order.

## Install

**From the built file**

1. download `BulkRename.rbxm` from the latest CI artifact
2. drop it in your Plugins folder (`%LOCALAPPDATA%\Roblox\Plugins`)
3. restart Studio

**From source**

```bash
foreman install
rojo build plugin.project.json --output BulkRename.rbxm
```

## Design notes

- **It only sets `.Name`.** No property writes, no child manipulation, no
  `Destroy`. The worst outcome of a bad input is a bad name, and `Ctrl+Z` fixes it.
- **One undo step.** The whole batch is wrapped in `TryBeginRecording` /
  `FinishRecording`, so sixty renames undo as one action rather than sixty.
- **Preview before commit.** The panel shows the first and last resulting names for
  the current selection, so a wrong separator is visible before you pull the trigger.
- **Strip is reversible-ish.** "Strip prefixes and suffixes" removes what this plugin
  would have added, which is the case you actually hit: you tried a prefix and hated it.

## Layout

```
src/init.server.luau   toolbar button, selection handling, rename logic
src/ui/Builder.luau    builds the dock widget, returns handles and a small api
plugin.project.json    Rojo plugin project
```

The UI is built in code rather than a `.rbxmx` model so it diffs cleanly in git.
Property soup lives in `Builder.luau`; the logic stays in `init.server.luau`.

## CI

Selene and StyLua on every push. `rojo build` produces `BulkRename.rbxm` and uploads
it as an artifact, so the latest working plugin is always one download away.

## Licence

MIT.
