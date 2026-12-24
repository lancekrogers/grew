<p align="center">
  <img src="docs/assets/grew-logo.svg" width="360" alt="grew">
</p>
<p align="center"><strong>See what grew on your Mac's disk.</strong></p>
<p align="center">
  <a href="https://github.com/lancekrogers/grew/actions/workflows/ci.yml"><img src="https://github.com/lancekrogers/grew/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://github.com/anomalyco/blood"><img src="https://img.shields.io/badge/written%20in-Blood-e5383b.svg" alt="Written in Blood"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-e5383b.svg" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2015%2B%20Apple%20Silicon-e5383b.svg" alt="macOS 15 or newer on Apple Silicon">
</p>

**grew is a macOS command-line tool that shows which files and folders used up your disk space between two points in time.** It's written in the [Blood programming language](https://blood-lang.org).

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

There are no prebuilt binaries yet, so you build it from source. You need macOS 15 or newer on Apple Silicon, the Xcode Command Line Tools, [just](https://github.com/casey/just), and [Blood](https://github.com/anomalyco/blood#get-started).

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
- A hard-linked file counts once. APFS clones count in full each time, as they do in `du`.
- Other volumes, and iCloud folders that aren't downloaded, are skipped.
- Items under 1 MiB count towards their folder but aren't stored by name. Something that grew past 1 MiB since the older snapshot shows as new.
- Folders macOS won't let your terminal read are left out. `snap` says how many.

## Speed

Measuring a folder of 3 million files on an M4 Max:

| Tool | Time |
|---|---|
| `grew snap` | 10.3 s |
| `ncdu -t 8` (2.9.2) | 12.9 s |
| `du` | 57.0 s |

These are single runs, not a careful benchmark. `grew` and `du` reported the same total.

## Written in Blood

[Blood](https://github.com/anomalyco/blood) is a new systems programming language that compiles to native code. `grew` is about 800 lines of it, tests included, and a small example of a real Blood program:

| File | What it shows |
|---|---|
| [`scan.blood`](scan.blood) | Parallel folder scanning with tasks and the `walk` package's bulk directory reader (`getattrlistbulk`) |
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
