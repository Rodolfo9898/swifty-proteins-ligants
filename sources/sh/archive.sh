# shellcheck shell=bash
#
# archive.sh - the archive of the list (sources/ligands.txt, the file of the subject, untouched): is it there, is it the one
# sources/ligands.txt.sha256 names, and what it holds. Sourced by run.sh (it only defines functions). Needs log.sh.
# Variables it sets:
#   ARCHIVE   the archive in sources/: sources/ligands.txt; empty when there is none
#   LISTING   its ids, one per line, in its order (001, 011, ... ZZS); empty until archive_list has read and checked them
#   TOTAL     how many ids it holds
#
# The list is small (1243 ids, 5 KB): git keeps it whole, nothing is cut. sources/ligands.txt.sha256 says what it is, so that a
# list that was changed by mistake stops everything instead of reaching the app.

# archive_find   sets ARCHIVE from sources/.
archive_find()
{
	ARCHIVE=
	[ -f "sources/$LIST" ] && [ ! -L "sources/$LIST" ] && ARCHIVE=sources/$LIST
	return 0
}

# archive_sum FILE   prints the sha256 of FILE, with sha256sum (Linux) or shasum (macOS). Prints nothing when neither is there.
archive_sum()
{
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum -- "$1" | cut -d ' ' -f 1
	elif command -v shasum >/dev/null 2>&1; then
		shasum -a 256 -- "$1" | cut -d ' ' -f 1
	fi
}

# archive_check   when sources/ligands.txt.sha256 is there and a sha256 can be computed, an archive that is not the one it names stops
# everything.
archive_check()
{
	local want have

	[ -f "sources/$LIST.sha256" ] || return 0
	want=$(cut -d ' ' -f 1 "sources/$LIST.sha256")
	have=$(archive_sum "$ARCHIVE")
	[ -n "$have" ] || return 0
	[ "$have" = "$want" ] || log_fail "$ARCHIVE is not the list that sources/$LIST.sha256 names (sha256 $have, not $want)"
}

# archive_list   checks the archive, then reads its ids into LISTING and counts them in TOTAL. An id the RCSB does not have the shape
# of (one to three capital letters or digits), a blank line, a line with a carriage return or a twice-listed id stops everything:
# LISTING only has ids that were checked.
archive_list()
{
	local bad twice

	archive_check
	LISTING=$(cat -- "$ARCHIVE") || log_fail "cannot read $ARCHIVE"
	bad=$(grep -nvE '^[A-Z0-9]{1,3}$' -- "$ARCHIVE" | head -n 3 | tr '\r\n' '^ ')
	[ -z "$bad" ] || log_fail "$ARCHIVE holds lines that are not ligand ids (line:text, ^ is a carriage return): $bad"
	twice=$(sort -- "$ARCHIVE" | uniq -d | head -n 3 | tr '\n' ' ')
	[ -z "$twice" ] || log_fail "$ARCHIVE lists ids twice: $twice"
	TOTAL=$(grep -c '' -- "$ARCHIVE")
	[ "$TOTAL" -gt 0 ] || log_fail "there is no id in $ARCHIVE"
}
