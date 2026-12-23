#!/bin/sh
# Builds the menu into build/menu.pk3. POSIX shell only; see ./build.sh help.
set -eu
CDPATH='' cd "$(dirname "$0")"

usage() {
	cat <<'EOF'
usage: ./build.sh [command]

  (none)   build what is out of date and write build/menu.pk3
  clean    remove everything a build makes
  help     this text

Settings, from the environment or from a file build.local next to this script
(shell assignments such as FTEQCC=/opt/fteqcc/fteqcc; the environment wins):

  FTEQCC   the QuakeC compiler (default: fteqcc, else fteqcc64, on the PATH)
  PYTHON   the Python 3 interpreter (default: python3, else python)
EOF
}

die() {
	echo "build.sh: $*" >&2
	exit 1
}

settings() {
	env_fteqcc=${FTEQCC-}
	env_python=${PYTHON-}
	# shellcheck source=/dev/null
	if [ -f build.local ]; then . ./build.local; fi
	FTEQCC=${env_fteqcc:-${FTEQCC-}}
	PYTHON=${env_python:-${PYTHON-}}

	# run it: on Windows a python3 that only opens the store can be on the PATH
	for p in python3 python; do
		if [ -z "$PYTHON" ] && "$p" -c '' >/dev/null 2>&1; then PYTHON=$p; fi
	done
	[ -n "$PYTHON" ] || die "no Python 3 found; install it or set PYTHON"
	"$PYTHON" -c 'import sys; sys.exit(sys.version_info[0] != 3)' >/dev/null 2>&1 ||
		die "PYTHON=$PYTHON does not run as Python 3"

	for c in fteqcc fteqcc64; do
		if [ -z "$FTEQCC" ] && command -v "$c" >/dev/null 2>&1; then FTEQCC=$c; fi
	done
	[ -n "$FTEQCC" ] || die "no QuakeC compiler found; put fteqcc on the PATH or set FTEQCC"
	command -v "$FTEQCC" >/dev/null 2>&1 || die "QuakeC compiler FTEQCC=$FTEQCC not found"

	export PYTHONDONTWRITEBYTECODE=1
}

# packages <module>...: ends the build when one of them cannot be imported
packages() {
	for m in "$@"; do
		"$PYTHON" -c "import $m" >/dev/null 2>&1 ||
			die "Python package $m is missing; run: $PYTHON -m pip install -r requirements.txt"
	done
}

# stale <made> <path>...: true when <made> is missing, or when a path is
# missing or newer than it (directories are searched)
stale() {
	made=$1
	shift
	[ -e "$made" ] || return 0
	newer=$(find "$@" -newer "$made" 2>/dev/null) || return 0
	[ -n "$newer" ]
}

# generate <stamp> <script> <argument>...
generate() {
	stamp=$1
	shift
	echo "== $1"
	rm -f "$stamp"
	"$PYTHON" "$@"
	: >"$stamp"
}

# Each step lists its inputs and then its own outputs, so that an output that
# was deleted or replaced is made again too.
build() {
	stamps=build/.stamps
	mkdir -p "$stamps"

	if stale $stamps/fonts tools/fonts.py fonts/unbounded/*.ttf fonts/manrope/*.ttf \
		fonts/jetbrainsmono/*.ttf fonts/inst qc/fontdata.qc build/gfx/neo/f; then
		packages PIL fontTools
		rm -rf fonts/inst build/gfx/neo/f
		generate $stamps/fonts tools/fonts.py . build
	fi

	if stale $stamps/art tools/art.py $stamps/fonts qc/artdata.qc build/gfx/neo; then
		packages PIL numpy
		for p in build/gfx/neo/*; do
			[ "$p" = build/gfx/neo/f ] || rm -rf "$p"
		done
		generate $stamps/art tools/art.py . build
	fi

	if stale $stamps/sfx tools/sfx.py build/sound/neo; then
		packages numpy
		rm -rf build/sound
		generate $stamps/sfx tools/sfx.py build
	fi

	if stale $stamps/probe tools/probegen.py qc/defs.qc qc/probe.qc; then
		generate $stamps/probe tools/probegen.py qc/defs.qc qc/probe.qc
	fi

	if stale build/menu.dat qc/*.qc qc/progs.src tools/compile.py tools/progsdump.py; then
		echo "== tools/compile.py"
		"$PYTHON" tools/compile.py "$FTEQCC" build/menu.dat
	fi

	if stale build/menu.pk3 tools/pack.py build/menu.dat build/gfx build/sound; then
		echo "== tools/pack.py"
		"$PYTHON" tools/pack.py build build/menu.pk3
		state=built
	else
		state="up to date"
	fi
	echo "build/menu.pk3: $state, $(($(wc -c <build/menu.pk3))) bytes"
}

case ${1-} in
'')
	settings
	build
	;;
clean)
	rm -rf build fonts/inst tools/__pycache__ qc/menu.dat qc/menu.lno \
		qc/fontdata.qc qc/artdata.qc qc/probe.qc
	;;
help | -h | --help)
	usage
	;;
*)
	usage >&2
	exit 2
	;;
esac
