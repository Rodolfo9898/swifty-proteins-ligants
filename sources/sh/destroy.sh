# shellcheck shell=bash
#
# destroy.sh - the opposite of dataset.sh: takes the list (ligands.txt) out of this folder, so that only what git keeps is left (run.sh,
# sources/, the README). Sourced by run.sh (it only defines functions). Needs log.sh and archive.sh, and the archive found
# (archive_find), except destroy_all, which needs only log.sh. Variables it sets:
#   REMOVED   1 when it removed ligands.txt, 0 otherwise
#   KEPT      1 when ligands.txt is here and was kept (it differs from the archive, or cannot be removed), empty otherwise

# destroy_dataset   removes ligands.txt when it is still the archive's own (compared byte for byte). It keeps, and names, a ligands.txt
# that was changed or that cannot be removed: it never deletes what somebody wrote. Without an archive nothing says what is the list,
# and nothing is removed.
destroy_dataset()
{
	REMOVED=0
	KEPT=
	[ -n "${ARCHIVE:-}" ] || return 0
	[ -e "$LIST" ] || [ -L "$LIST" ] || return 0
	trap '' INT TERM HUP						# (cleaning is not stopped half way)
	if [ -f "$LIST" ] && [ ! -L "$LIST" ] && cmp -s -- "$ARCHIVE" "$LIST" && rm -f -- "$LIST"; then
		REMOVED=1
		log_say "removed the list ($LIST)."
	else
		KEPT=1
		log_say "kept $LIST: it differs from $ARCHIVE or cannot be removed (./run.sh --purge removes it whatever it holds)."
	fi
	return 0
}

# destroy_all   removes ligands.txt whatever it holds. Unlike destroy_dataset it compares nothing and needs no archive: it comes back
# with ./run.sh. A folder in place of ligands.txt is left alone.
destroy_all()
{
	REMOVED=0
	if [ -d "$LIST" ] && [ ! -L "$LIST" ]; then
		log_fail "$LIST is a folder: it is not removed (remove it by hand)"
	elif [ ! -e "$LIST" ] && [ ! -L "$LIST" ]; then
		log_say "there is no $LIST here."
		return 0
	fi
	trap '' INT TERM HUP						# (cleaning is not stopped half way)
	rm -f -- "$LIST" || log_fail "could not remove $LIST"
	REMOVED=1
	log_say "removed $LIST."
}
