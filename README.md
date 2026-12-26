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

Tools like `du` and `ncdu` show what is big. `grew` shows what changed since last time.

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

`grew` can only compare with a time you ran it, so run it now and then.

## Stop

Nothing runs in the background, so there is nothing to turn off. To stop a run part way, press Ctrl-C. Nothing is saved.

## Uninstall

```sh
grew --uninstall
```

It lists what it will delete and asks first: the program and the sizes it saved. If you used Homebrew, run `brew uninstall grew` afterwards to remove the program itself.

## What it saves

`grew` only reads the folders it measures. It never changes or deletes your files, and it never uses the network. Sizes are kept in one file, `~/.local/share/grew/grew.db`. Set `GREW_DB` to keep it somewhere else.

Old runs thin out by themselves: every run is kept for two days, then one a day for 60 days, then one a week for a year.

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

[Blood](https://github.com/anomalyco/blood) is a new systems programming language that compiles to native code. `grew` is about 1,100 lines of it, tests included, and a small example of a real Blood program:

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
