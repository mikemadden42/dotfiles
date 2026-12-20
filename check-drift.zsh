#!/usr/bin/env zsh
# Compare every tracked dotfile with its copy in the home directory.
#
# usage: check-drift.zsh [-d] [-m]
#   -d  show a diff for each drifted file (- repo, + home)
#   -m  list the files that are not in the home directory
#
# Exits 1 if any file has drifted unexpectedly, 0 otherwise.

emulate -L zsh
setopt pipe_fail

usage() { print -r -- "usage: ${ZSH_SCRIPT:t} [-d] [-m]"; }

show_diff=0 show_missing=0
while getopts dmh opt; do
	case $opt in
	d) show_diff=1 ;;
	m) show_missing=1 ;;
	h)
		usage; exit 0
		;;
	*)
		usage >&2; exit 2
		;;
	esac
done
if ((OPTIND <= $#)); then
	usage >&2; exit 2
fi

repo=${ZSH_SCRIPT:A:h}

if [[ $OSTYPE == darwin* ]]; then
	vscode="$HOME/Library/Application Support/Code/User"
	sublime="$HOME/Library/Application Support/Sublime Text/Packages/User"
else
	vscode="$HOME/.config/Code/User"
	sublime="$HOME/.config/sublime-text/Packages/User"
fi

# Set $target to where a repo file lives in home, or to "" to skip the file.
locate() {
	target="$HOME/$1"
	case $1 in
	README.md | check-drift.zsh | fedora-* | alma-*) target="" ;;
	settings.json) target="$vscode/$1" ;;
	*.sublime-*) target="$sublime/$1" ;;
	# Both variants install as ~/.bash_profile; check the one for this OS.
	.bash_profile) [[ $OSTYPE == darwin* ]] && target="" ;;
	.bash_profile_macos)
		if [[ $OSTYPE == darwin* ]]; then target="$HOME/.bash_profile"; else target=""; fi
		;;
	esac
}

# Print a file without the parts that are meant to differ between machines.
# Any other change to these files still counts as drift.
normalize() {
	case $1 in
	.gitconfig) sed -E '/^[[:space:]]*(name|email)[[:space:]]*=/d' "$2" ;;
	.hgrc) sed -E '/^[[:space:]]*username[[:space:]]*=/d' "$2" ;;
	.codex/config.toml) awk '/^\[/ { skip = /^\[projects\./ } !skip && NF' "$2" ;;
	*) cat "$2" ;;
	esac
}

# NUL-separated, so git does not quote unusual file names.
list=$(git -C "$repo" ls-files -z) || exit 2
files=(${(0)list})

same=() drifted=() expected=() missing=()
for file in $files; do
	locate $file
	[[ -n $target ]] || continue
	# Tracked, but deleted from the working tree.
	[[ -e $repo/$file ]] || continue
	# A broken symlink is drift, not a missing file.
	if [[ ! -e $target && ! -L $target ]]; then
		missing+=($file)
	elif cmp -s "$repo/$file" "$target" 2>/dev/null; then
		same+=($file)
	elif [[ -e $target ]] && cmp -s <(normalize $file "$repo/$file") <(normalize $file "$target"); then
		expected+=($file)
	else
		drifted+=($file)
	fi
done

print -r -- "$#same match, $#drifted drifted, $#expected differ as expected, $#missing not in home"

if (($#drifted)); then
	print "\nDrifted:"
	for file in $drifted; do
		print -r -- "  $file"
		if ((show_diff)); then
			locate $file
			diff -u "$repo/$file" "$target"
		fi
	done
fi
if (($#expected)); then
	print "\nExpected differences:"
	print -rl -- "  "$^expected
fi
if ((show_missing && $#missing)); then
	print "\nNot in home:"
	print -rl -- "  "$^missing
fi

(($#drifted == 0))
