# grew

Shows what grew on your disk between two points in time. macOS only.

```sh
grew snap            # measure your home folder and save the sizes
grew diff            # what changed since the snapshot before
grew diff 3 7        # compare two snapshots by id
grew list            # saved snapshots
```

`diff` charges each changed byte to one place: the deepest folder or file whose own change is at least `--min` (10 MB by default). Smaller changes roll up into the folder above, so the rows add up to the change in the total. A folder that appeared or vanished is one row.

`grew` only reads the folders it measures. It writes one file, `~/.local/share/grew/grew.db`, an SQLite database. Set `GREW_DB` to keep it somewhere else.

## What the numbers mean

- Sizes are disk space used, in decimal units like Finder's.
- A hard-linked file counts once. APFS clones count in full each time, as they do in `du`.
- Other volumes, and iCloud folders that aren't downloaded, are skipped.
- Items under 1 MiB count towards their folder but aren't stored by name. Something that grew past 1 MiB since the older snapshot shows as new.
- Folders macOS won't let your terminal read are left out. `snap` says how many.

## Build

Written in [Blood](https://github.com/anomalyco/blood) 0.0.22, which is pre-alpha. `just build`, `just test`, `just check`, `just install`.
