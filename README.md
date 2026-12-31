[![BloodPkg](https://bloodpkg.org/badge/lancekrogers/grew.svg)](https://bloodpkg.org/pkg/lancekrogers/grew/)

<p align="center">
  <img src="docs/assets/grew-logo.svg" width="360" alt="grew">
</p>
<p align="center"><strong>See what grew on your disk.</strong></p>
<p align="center">
  <a href="https://github.com/lancekrogers/grew/actions/workflows/ci.yml"><img src="https://github.com/lancekrogers/grew/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/written%20in-Blood-e5383b.svg" alt="Written in Blood"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-e5383b.svg" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/platforms-macOS%20%7C%20Linux-e5383b.svg" alt="macOS and Linux">
</p>

**grew is a command-line tool for macOS and Linux that shows which files and folders used up your disk space between two points in time.** It's written in the [Blood programming language](https://blood-lang.org).

`du` lists how big every folder is now. `grew` remembers the sizes and shows only what changed since you last looked. Both agree on the total.

```console
$ grew
~ is using 610.1 GB, 8.4 GB more than 4 days ago (2026-12-20 09:15).

Grew
    +7.9 GB  ~/.cache/models/new-model.bin  (new)
    +1.2 GB  ~/projects/site/node_modules  (now 1.6 GB)

Shrank
   -812.4 MB  ~/Downloads/old-installer.dmg  (deleted)

Everything else: +112.6 MB
```

## Install

With [Homebrew](https://brew.sh), on macOS or Linux:

```sh
brew install lancekrogers/tap/grew
```

Or without it:

```sh
curl -fsSL https://raw.githubusercontent.com/lancekrogers/grew/main/install.sh | sh
```

The script puts `grew` in `~/.local/bin` and doesn't need `sudo`. `grew` runs on Macs with Apple Silicon (macOS 15 or newer) and on Linux, x86-64 or ARM64, any distribution. There is no Windows version.

## Use

```sh
grew
```

That's all. The first run shows your biggest folders and saves their sizes. Each run after that shows what changed since the last one.

```sh
grew ~/projects          # another folder
grew --since 7d          # what changed in the last week (also 12h, 2w or 2026-12-20)
grew --min 1M            # show smaller changes too (default 10M)
grew --list              # earlier runs
grew --json              # for scripts
```

## Run it daily

`grew` can only compare with a time it has measured. To have it measure by itself:

```sh
grew --daily on            # your home folder
grew --daily on ~/projects # another folder as well
grew --daily off           # stop
```

This adds one line to your shell's startup file (zsh, bash or fish). When you open a terminal, `grew` measures the folder quietly in the background, at most once a day, at low priority. Then, when your disk fills up, `grew --since 7d` already has the answer. Plain `grew` still compares with the last time you looked, not with a daily run.

On a day you don't open a terminal, nothing is measured.

## Stop

Press Ctrl-C to stop a run part way. Nothing is saved. Nothing runs by itself unless you turn on daily runs, and `grew --daily off` turns those off, removes the line it added and keeps your earlier runs.

## Uninstall

```sh
grew --uninstall
```

It lists what it will delete and asks first: the program, the sizes it saved, and its line in your startup file. If you used Homebrew, run `brew uninstall grew` afterwards to remove the program itself.

## What it saves

`grew` only reads the folders it measures. It never changes or deletes the files in them, and it never uses the network. Sizes are kept in one file, `~/.local/share/grew/grew.db`. Set `GREW_DB` to keep it somewhere else.

Old runs thin out by themselves: every run is kept for two days, then one a day for 60 days, then one a week for a year. The last run you looked at is always kept.

## How changes are counted

Each changed byte is charged to one place: the deepest folder or file whose own change is at least `--min`. Smaller changes roll up into the folder above, so the rows add up to the change in the total. A folder that appeared or vanished is one row.

- Sizes are disk space used, in decimal units like Finder's.
- A hard-linked file counts once. Copies that share space (APFS clones, Btrfs and XFS reflinks) count in full each time, as they do in `du`.
- Other volumes, Btrfs subvolumes inside the folder, and iCloud folders that aren't downloaded are skipped.
- Items under 1 MiB count towards their folder but aren't stored by name. Something that grew past 1 MiB since the earlier run shows as new.
- The contents of folders you don't have permission to read are left out. `grew` says how many.

## Speed

Each machine measured a folder of about 3 million files:

| Tool | MacBook, M4 Max | Linux, Ryzen 9 3900X, ext4 |
|---|---|---|
| `grew` | 10.3 s | 2.1 s |
| `ncdu -t 8` (2.9.2) | 12.9 s | not tested |
| `du` | 57.0 s | 8.0 s |

These are single runs on different folders, with the file system already cached on Linux, not a careful benchmark. `grew` and `du` reported the same total on both.

## Written in Blood

[Blood](https://github.com/anomalyco/blood) is a new systems programming language that compiles to native code. `grew` is about 1,300 lines of it, tests included, and a small example of a real Blood program:

| File | What it shows |
|---|---|
| [`scan.blood`](scan.blood) | Parallel folder scanning with tasks, using `getattrlistbulk` on macOS and `statx` on Linux |
| [`store.blood`](store.blood) | SQLite through `sql` and `sql.sqlite` |
| [`diff.blood`](diff.blood) | Working out which path each change belongs to |
| [`main.blood`](main.blood) | A command-line interface from `@derive(cli.Command)` |
| [`diff_tests.blood`](diff_tests.blood) | A property test: on random folder trees, the rows always add up |

Blood is pre-alpha and changes often, so `package.blood` pins version 0.0.22.

## Build from source

You need [just](https://github.com/casey/just), [Blood](https://github.com/anomalyco/blood#get-started), and the Xcode Command Line Tools on macOS, or Clang 16+ and Git on Linux.

```sh
git clone https://github.com/lancekrogers/grew.git
cd grew
just install   # build and copy to ~/.local/bin
just test      # run the tests
just check     # type-check and lint
```

## License

[MIT](LICENSE) The downloads also contain Blood's libraries and, on Linux, musl. Their licenses are in [`licenses`](licenses).
