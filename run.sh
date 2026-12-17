#!/usr/bin/env bash

# Ligands, the list of ligands of the Swifty Proteins project (ligands.txt, from the subject).
#
# This is the main. The work is in the modules of sources/sh/, which only define functions (they are loaded here, in this order):
#
#   sources/sh/log.sh      the messages, and the errors that stop everything
#   sources/sh/archive.sh  finds the archive in sources/, checks it against its sha256 and reads its ids
#   sources/sh/dataset.sh  checks that the list is here, and extracts it from the archive when it is missing
#   sources/sh/destroy.sh  removes the list again, so that only what git keeps is left
#
# git keeps this script, the modules and the archive (sources/ligands.txt, the file of the subject untouched, and its sha256 in
# sources/ligands.txt.sha256), and not the list the project reads. It is extracted from the archive into ligands.txt, at the root of
# this folder. A ligands.txt that is already here is never overwritten, and one that was changed is never removed but by --purge.
#
#   ./run.sh              extract the list when it is missing (nothing when it is here)
#   ./run.sh --quiet      the same, saying nothing when nothing is missing (for a Makefile or the tests of a project that uses this one)
#   ./run.sh --destroy    remove the list, when it is still the archive's own
#   ./run.sh --purge      remove ligands.txt whatever it holds (for make fclean: it all comes back)

[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"	# started with "sh run.sh": this file needs bash

LIST=ligands.txt					# the file of this folder the list is extracted to (one id per line)

ROOT=$(cd -- "$(dirname -- "$0")" && pwd) || exit 1
cd -- "$ROOT" || exit 1					# the list is extracted in the folder of this script, wherever it is started from

for module in log archive dataset destroy; do
	[ -f "$ROOT/sources/sh/$module.sh" ] || { echo "Ligands: sources/sh/$module.sh is missing" >&2; exit 1; }
	. "$ROOT/sources/sh/$module.sh"
done

main()
{
	local mode=extract usage="usage: ./run.sh [--quiet | --destroy | --purge]"

	case ${1:-} in
		'') ;;
		--quiet) QUIET=1 ;;
		--destroy) mode=destroy ;;
		--purge) mode=purge ;;
		*) log_fail "$usage" ;;
	esac
	[ $# -le 1 ] || log_fail "$usage"
	case $mode in
		extract)
			dataset_ensure
			;;
		purge)						# (no archive to read)
			destroy_all
			;;
		destroy)
			archive_find
			[ -n "$ARCHIVE" ] || log_fail "no archive in sources/ (sources/$LIST) to tell what the list is"
			destroy_dataset
			[ "$REMOVED" -gt 0 ] || [ -n "$KEPT" ] || log_say "the list is not here."
			;;
	esac
}

main "$@"
