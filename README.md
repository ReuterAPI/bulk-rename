# Bulk Rename (Roblox Studio plugin)

Renames every selected instance in one go: prefix, suffix, find/replace, and optional numbering with zero padding.

Studio's rename dialog does one instance at a time. Sixty parts by hand is an afternoon gone.

## What it does

| Field | Effect on `Part` |
|---|---|
| Prefix `Prop_` | `Prop_Part` |
| Suffix `_v2` | `Part_v2` |
| Find `Part` -> `Wall` | `Wall` |
| Sequence on, start 1, padding 3, separator `_` | `Wall_001`, `Wall_002`, ... |

Applies to the current selection, in selection order.

## Install

From the built file:

1. download `BulkRename.rbxm` from the latest CI run
2. drop it into `%LOCALAPPDATA%\Roblox\Plugins`
3. restart Studio

From source:

```bash
foreman install
rojo build plugin.project.json --output BulkRename.rbxm
```

## Notes

- It only sets `.Name`. No property writes, no children touched, no `Destroy`. Worst case is a bad name and Ctrl+Z.
- One undo step for the whole batch, via `TryBeginRecording` / `FinishRecording`.
- The panel previews the first and last resulting names before you commit, so a wrong separator shows up early.
- "Strip prefixes and suffixes" removes what this plugin would have added, for when you tried a prefix and changed your mind.

## Layout

```
src/init.server.luau   toolbar button, selection handling, rename logic
src/ui/Builder.luau    builds the dock widget, returns handles and a small api
plugin.project.json    Rojo plugin project
```

The UI is built in code instead of an `.rbxmx` so it diffs properly in git. Widget code stays in `Builder.luau`, logic in `init.server.luau`.

## CI

Selene, StyLua and `rojo build` on every push. The `.rbxm` goes up as an artifact.

MIT.
