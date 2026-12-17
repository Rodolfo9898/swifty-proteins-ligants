*This project has been created as part of the 42 curriculum by rperez-t.*

# swifty-proteins-ligants

## Description

The list of ligands of the Swifty Proteins project, as provided with the subject (`ligands.txt`),
kept so that it can be used as a git submodule. Nothing in the list was modified: it is byte for
byte the file of the subject.

Git keeps the archive and the launcher (`run.sh` and its modules), and not the list the project
reads. `run.sh` extracts the archive to `ligands.txt` the first time it runs, and again whenever
it is missing; `./run.sh --destroy` removes it again, and the folder is back to what git keeps. A
fresh clone is one `./run.sh` away from the list.

The list is 1243 ligand ids, one per line, in the order of the subject (`001` first, `ZZS` last):
each is the three-character (or shorter) id of a chemical component of the RCSB, made of capital
letters and digits, and names the file the app fetches, `files.rcsb.org/ligands/view/<ID>.cif`.
No id is listed twice, and the lines end in `\n` alone.

What git keeps:

| File | What it is |
|---|---|
| `sources/ligands.txt` | The list of the subject, untouched. It is 5 KB: git keeps it whole, nothing is cut |
| `sources/ligands.txt.sha256` | The sha256 of that list, as `sha256sum` prints it, so that a list changed by mistake is noticed before it reaches the app |
| `run.sh` | The main: loads the modules, makes sure the list is in `ligands.txt` (extracting it when it is missing), or removes it |
| `sources/sh/log.sh` | The messages, and the errors that stop everything |
| `sources/sh/archive.sh` | Finds the archive in `sources/`, checks it against its sha256, reads its ids and checks each of them |
| `sources/sh/dataset.sh` | Checks that the list is in `ligands.txt`, and extracts it from the archive when it is missing |
| `sources/sh/destroy.sh` | The opposite: removes `ligands.txt`, so that only what git keeps is left |
| `.gitignore` | Ignores everything at the root but `run.sh`, `sources/` and the README, so the list (and what a program writes next to it) is never committed |
| `README.md` | This file |

What `run.sh` extracts (and git ignores): `ligands.txt`, the list the project reads.

## Instructions

### Requirements

- `bash`, and the usual `cat`, `cmp`, `cp`, `grep`, `sort`, `uniq`.
- `sha256sum` (Linux) or `shasum` (macOS) to check the archive. Without them, the check is
  skipped.

### Running

```sh
./run.sh
```

It works in the folder it is in, so it can be started from anywhere (`./data/run.sh` from the
Swifty Proteins repository). In order:

1. It finds the archive, `sources/ligands.txt`. When `sources/ligands.txt.sha256` is there, an
   archive that is not the one it names stops everything.
2. It reads the ids of the archive and checks each of them: a line that is not one to three
   capital letters or digits (a blank line, a `\r` of Windows, a lowercase id) or an id listed
   twice stops everything.
3. It looks for `ligands.txt`. If it is there and is the archive's, nothing is extracted:
   `Ligands: the list is here (1243 ids).` If it is missing, it is copied from the archive:
   `Ligands: extracting the list (1243 ids) from sources/ligands.txt.`, then
   `Ligands: done: 1243 ids in ligands.txt, from 001 to ZZS.` A `ligands.txt` that is there
   but differs from the archive is never overwritten: it is kept and named.

The copy is written next to `ligands.txt` and renamed into place, so a `ligands.txt` is
always whole: never half a list.

`./run.sh --quiet` does the same, but says nothing when the list is already there: it is for a
Makefile or the tests of a project that uses this repository as a submodule.

`./run.sh --destroy` removes the list, when it is still the archive's own (compared byte for
byte). It says `Ligands: removed the list (ligands.txt).`, or `the list is not here.` when there
is nothing to remove.

Nothing that somebody wrote is ever removed. A `ligands.txt` that was changed is kept and named
(`Ligands: kept ligands.txt: it differs from sources/ligands.txt ...`). Delete it by hand to get
the folder back to what git keeps, or use `--purge`.

`./run.sh --purge` removes `ligands.txt` whatever it holds. It compares nothing and needs no
archive: `make fclean` in Swifty Proteins uses it. It says `Ligands: removed ligands.txt.`, or
`there is no ligands.txt here.`. The list comes back with `./run.sh`.

It stops, with a message, when there is no archive in `sources/`, when the archive is not the
one of `sources/ligands.txt.sha256`, or when one of its lines is not a ligand id.

### How `run.sh` is organized

`run.sh` is only the main. It moves to its own folder, loads the modules of `sources/sh/` in this
order (`log`, `archive`, `dataset`, `destroy`), and its `main` function does the work:
`dataset_ensure` (steps 1 to 3), `destroy_dataset` for `--destroy`, or `destroy_all` for
`--purge`.

The modules only define functions, so nothing happens when one is loaded. The functions start
with the name of their module: `log_say`, `log_warn`, `log_fail`, `archive_find`,
`archive_sum`, `archive_check`, `archive_list`, `dataset_look`, `dataset_extract`,
`dataset_ensure`, `dataset_first`, `dataset_last`, `destroy_dataset`, `destroy_all`. The few
variables they share are in capitals (`LIST`, `ARCHIVE`, `LISTING`, `TOTAL`, `MISSING`,
`CHANGED`, `REMOVED`, `KEPT`, `QUIET`) and are listed at the top of the module that sets them.
To add a module, put the file in `sources/sh/` and its name in the `for module in ...` line of
`run.sh`.

### Starting over

To get the list back as the archive has it (after it was edited by hand, for one), remove it
and run `./run.sh` again, or `./run.sh --purge` then `./run.sh`.

To use another version of the list, replace `sources/ligands.txt` and write its sha256 again:

```sh
cd sources && sha256sum ligands.txt > ligands.txt.sha256
```

Then, in Swifty Proteins, `make ligand-ids` writes the ids again into the app
(`sources/mandatory/frontend/ligands/ligandIds.ts`).

Without `run.sh`:

```sh
cp sources/ligands.txt ligands.txt
```

## Resources

- The Swifty Proteins subject, and the `ligands.txt` it links to.
- The ids are those of the Chemical Component Dictionary of the wwPDB, served by the RCSB:
  [files.rcsb.org/ligands/view/](https://files.rcsb.org/ligands/view/),
  [the dictionary](https://www.wwpdb.org/data/ccd).
- [`man sha256sum`](https://man.archlinux.org/man/sha256sum.1), [`man cmp`](https://man.archlinux.org/man/cmp.1)
