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

Tools like `du` and `ncdu` show what is big. `grew` shows what changed: take a snapshot today, take another when the disk fills up, and compare them.

```console
$ grew diff
/Users/you/work: +169.8 MB, now 277.8 MB
from 2026-12-20 09:15 (snapshot 1) to 2026-12-24 16:48 (snapshot 2)

     change         now
  +188.7 MB    188.7 MB  /Users/you/work/cache/models/new.bin  (new)
   -62.9 MB        0 KB  /Users/you/work/cache/models/old.bin  (gone)
   +39.8 MB     39.8 MB  /Users/you/work/projects/site/node_modules  (new)
    +4.1 MB              smaller changes
```

## Install

There are no prebuilt binaries yet, so you build it from source. You need [just](https://github.com/casey/just), [Blood](https://github.com/anomalyco/blood#get-started), and:

| System | Needs |
|---|---|
| macOS 15 or newer, Apple Silicon | Xcode Command Line Tools |
| Linux, x86-64 or ARM64 | glibc 2.27+, Clang 16+, Git |

On an Intel CPU older than Haswell or an AMD CPU older than Zen, run `export BLOOD_CPU=generic` before you build. Windows isn't supported.

```sh
git clone https://github.com/lancekrogers/grew.git
cd grew
just install   # builds grew and copies it to ~/.local/bin
```

Make sure `~/.local/bin` is on your `PATH`.

## Use

```sh
grew snap            # measure your home folder and save the sizes
grew snap ~/work     # measure another folder
grew diff            # what changed since the snapshot before
grew diff 3 7        # compare two snapshots by id
grew diff --min 1G   # only changes of 1 GB or more
grew diff --json     # the same, for scripts
grew list            # saved snapshots
```

`grew` only reads the folders it measures. Snapshots go in an SQLite database at `~/.local/share/grew/grew.db`. Set `GREW_DB` to keep it somewhere else.

## How changes are counted

Each changed byte is charged to one place: the deepest folder or file whose own change is at least `--min` (10 MB by default). Smaller changes roll up into the folder above, so the rows add up to the change in the total. A folder that appeared or vanished is one row.

- Sizes are disk space used, in decimal units like Finder's.
- A hard-linked file counts once. Copies that share space (APFS clones, Btrfs and XFS reflinks) count in full each time, as they do in `du`.
- Other volumes, Btrfs subvolumes inside the folder, and iCloud folders that aren't downloaded are skipped.
- Items under 1 MiB count towards their folder but aren't stored by name. Something that grew past 1 MiB since the older snapshot shows as new.
- The contents of folders you don't have permission to read are left out. `snap` says how many.

## Speed

Each machine measured a folder of about 3 million files:

| Tool | MacBook, M4 Max | Linux, Ryzen 9 3900X, ext4 |
|---|---|---|
| `grew snap` | 10.3 s | 2.1 s |
| `ncdu -t 8` (2.9.2) | 12.9 s | not tested |
| `du` | 57.0 s | 8.0 s |

These are single runs on different folders, with the file system already cached on Linux, not a careful benchmark. `grew` and `du` reported the same total on both.

## Written in Blood

[Blood](https://github.com/anomalyco/blood) is a new systems programming language that compiles to native code. `grew` is about 800 lines of it, tests included, and a small example of a real Blood program:

| File | What it shows |
|---|---|
| [`scan.blood`](scan.blood) | Parallel folder scanning with tasks, using `getattrlistbulk` on macOS and `statx` on Linux |
| [`store.blood`](store.blood) | SQLite through `sql` and `sql.sqlite` |
| [`diff.blood`](diff.blood) | Working out which path each change belongs to |
| [`main.blood`](main.blood) | A command-line interface from `@derive(cli.Command)` |
| [`diff_tests.blood`](diff_tests.blood) | A property test: on random folder trees, the rows always add up |

Blood is pre-alpha and changes often, so `package.blood` pins version 0.0.22.

## Develop

```sh
just test    # run the tests
just check   # type-check and lint
just build   # build bin/grew
```

## License

[MIT](LICENSE)
