# shellcheck shell=bash
#
# dataset.sh - the list itself, ligands.txt at the root of this folder: is it here, and if not, put it back from the archive.
# Sourced by run.sh (it only defines functions). Needs log.sh and archive.sh. Variables it sets:
#   MISSING   1 when ligands.txt is not here, empty when it is
#   CHANGED   1 when ligands.txt is here but is not the archive's (somebody edited it), empty otherwise

# dataset_look   sets MISSING and CHANGED.
dataset_look()
{
	MISSING=
	CHANGED=
	if [ ! -e "$LIST" ] && [ ! -L "$LIST" ]; then
		MISSING=1
	elif [ ! -f "$LIST" ] || [ -L "$LIST" ] || ! cmp -s -- "$ARCHIVE" "$LIST"; then
		CHANGED=1
	fi
}

# dataset_extract   copies the archive to ligands.txt. Only called when ligands.txt is not here: a file that is here is never
# overwritten.
dataset_extract()
{
	local tmp=".$LIST.$$"

	cp -p -- "$ARCHIVE" "$tmp" || { rm -f -- "$tmp"; log_fail "cannot write $LIST"; }
	mv -f -- "$tmp" "$LIST" || { rm -f -- "$tmp"; log_fail "cannot write $LIST"; }
}

# dataset_ensure   the whole of it: returns when ligands.txt is here (putting it back when it was missing), stops the script when it
# cannot be. QUIET set says nothing when nothing was missing. A ligands.txt that differs from the archive is kept, and named.
dataset_ensure()
{
	archive_find
	[ -n "$ARCHIVE" ] || log_fail "there is no archive to make the list from (sources/$LIST)"
	archive_list
	dataset_look
	if [ -n "$CHANGED" ]; then
		log_warn "$LIST is here but is not $ARCHIVE: it is kept as it is (./run.sh --destroy keeps it too, ./run.sh --purge removes it)"
		return 0
	fi
	if [ -z "$MISSING" ]; then
		[ -n "${QUIET:-}" ] || log_say "the list is here ($TOTAL ids)."
		return 0
	fi
	log_say "extracting the list ($TOTAL ids) from $ARCHIVE."
	dataset_extract
	dataset_look
	[ -z "$MISSING$CHANGED" ] || log_fail "$LIST is still not $ARCHIVE after extracting it"
	log_say "done: $TOTAL ids in $LIST, from $(dataset_first) to $(dataset_last)."
}

# dataset_first, dataset_last   print the first and the last id of the list (the order of the subject).
dataset_first()
{
	printf '%s\n' "$LISTING" | head -n 1
}

dataset_last()
{
	printf '%s\n' "$LISTING" | tail -n 1
}
