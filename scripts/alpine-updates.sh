#!/bin/sh
# SPDX-FileCopyrightText: 2026 The PhonixPBX contributors
# SPDX-License-Identifier: Apache-2.0
# Alpine package updates since a build: compares the package lists of the
# build (phonix-<version>-<board>.packages, "apk info -v") with the current
# APKINDEX of the Alpine release. The nightly workflows use it to rebuild when
# Alpine has published updates (kernel, Asterisk, OpenSSL, ...).
#
#   scripts/alpine-updates.sh <dir>   print "<board>: <package> <built> -> <now>" per
#                                     changed package (nothing when up to date)
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
SRC=$ROOT
. image/lib/common.sh

dir=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for f in "$dir"/phonix-*.packages; do
	[ -f "$f" ] || die "no package lists in $dir"
	board=
	for p in image/profiles/*.conf; do
		b=$(basename "$p" .conf)
		case "$f" in *-"$b".packages) board=$b ;; esac
	done
	[ -n "$board" ] || die "unknown board: $f"
	# shellcheck disable=SC1090
	arch=$(. "image/profiles/$board.conf" && echo "$ARCH")
	if [ ! -f "$tmp/$arch" ]; then
		for c in main community; do
			wget -q -O "$tmp/index.tar.gz" "$ALPINE_MIRROR/$ALPINE_BRANCH/$c/$arch/APKINDEX.tar.gz"
			tar -xzOf "$tmp/index.tar.gz" APKINDEX >>"$tmp/$arch.index"
		done
		awk -F: '$1 == "P" { p = $2 } $1 == "V" { print p, $2 }' "$tmp/$arch.index" >"$tmp/$arch"
	fi
	# phonix and lego come from the build's local repository (build-apk.sh)
	awk -v board="$board" '
		NR == FNR { now[$1] = $2; next }
		match($0, /-[^-]+-r[0-9]+$/) {
			name = substr($0, 1, RSTART - 1)
			built = substr($0, RSTART + 1)
			if (name ~ /^(phonix|phonix-.*|lego)$/) next
			if (!(name in now)) print board ": " name " " built " -> (removed)"
			else if (now[name] != built) print board ": " name " " built " -> " now[name]
		}' "$tmp/$arch" "$f"
done
