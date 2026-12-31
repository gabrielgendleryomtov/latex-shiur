#!/usr/bin/env bash
# Tests: compile the test documents against the working tree, in parallel, and
# check what their PDFs say.
#
#   tests/run.sh             every test case and example
#   tests/run.sh WORD...     only those whose file names contain a WORD
#   tests/run.sh --mine      the documents listed in tests/mine.local (absolute
#                            paths, gitignored), checking only that they build
#
# Test cases (tests/cases/*.tex) state what their PDFs must show, in comment
# lines; see tests/check.py. Examples (tests/examples), and every version of a
# shiur made by scripts/newshiur, must build. Every document must build with no
# error and no missing character. The newshiur versions are compiled by
# scripts/buildshiur, which must also report an error in a broken copy of them, and in another
# recover from a damaged .aux and report a slide that is too full.

set -uo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
# outside TEXMFHOME, so that TeX never finds files from here in normal use
out=${SHIUR_TEST_OUT:-${XDG_CACHE_HOME:-$HOME/.cache}/shiur-tests}

docs() {
	if [[ ${1:-} = --mine ]]; then
		[[ -f $repo/tests/mine.local ]] || { echo "no tests/mine.local" >&2; exit 2; }
		grep -v -e '^\s*#' -e '^\s*$' "$repo/tests/mine.local"
		return
	fi
	local doc word
	# a fresh shiur from the starter script, with every version
	rm -rf "$out/starter"
	mkdir -p "$out/starter"
	(cd "$out/starter" && "$repo/scripts/newshiur" --hebrew-only --large-print --presenter-pages --font FreeSerif \
		--author "A. Teacher" starter >/dev/null)
	for doc in "$repo"/tests/cases/*.tex "$repo"/tests/examples/*.tex "$out"/starter/starter/*.tex; do
		grep -q '\\documentclass' "$doc" || continue  # bodies are \input by others
		if (($#)); then
			for word; do [[ $(basename "$doc") = *"$word"* ]] && echo "$doc" && break; done
		else
			echo "$doc"
		fi
	done
}

# one DOC: compile it once (from its own directory, for relative paths) and check it
one() {
	local doc=$1 id dir
	id=${doc#"$repo"/tests/}
	id=${id#"$out"/}
	id=${id#"$HOME"/}
	id=${id%.tex}
	if [[ $doc = "$out"/starter/* ]]; then  # compiled already, by buildshiur
		python3 -I "$repo/tests/check.py" "$id" "$doc" "${doc%.tex}.pdf" \
			"$(dirname "$doc")/build/$(basename "$doc" .tex).log"
		return
	fi
	dir=$out/${id//\//__}
	rm -rf "$dir"
	mkdir -p "$dir"
	# "%! runs: N" compiles N times, for what is read back from the .aux
	runs=$(sed -n 's/^%! *runs: *\([0-9]*\).*/\1/p' "$doc" | head -1)
	# "%! engine: NAME" compiles with that instead of xelatex
	local engine
	engine=$(sed -n 's/^%! *engine: *\([a-z]*\).*/\1/p' "$doc" | head -1)
	# "%! deck: FILE" first makes the slides whose notes this sets
	local deck input
	deck=$(sed -n 's/^%! *deck: *\(.*[^ ]\) *$/\1/p' "$doc" | head -1)
	input=$(basename "$doc")
	if [[ -n $deck ]]; then
		(cd "$(dirname "$doc")" && TEXINPUTS="$repo//:" timeout 900 xelatex -interaction=nonstopmode \
			-halt-on-error -output-directory="$dir" -jobname=deck "$deck" >/dev/null 2>&1)
		input="\\def\\shiurdeck{$dir/deck}\\input{$input}"
	fi
	for ((run = 1; run <= ${runs:-1}; run++)); do
		(cd "$(dirname "$doc")" &&
			TEXINPUTS="$repo//:" timeout 900 "${engine:-xelatex}" -interaction=nonstopmode -halt-on-error \
				-output-directory="$dir" -jobname=doc "$input" >/dev/null 2>&1) || break
	done
	python3 -I "$repo/tests/check.py" "$id" "$doc" "$dir/doc.pdf" "$dir/doc.log"
}
export -f one
export repo out

# buildshiur: compile the starter and two altered copies, side by side; print a result line for each
buildshiur() {
	local dir=$out/starter
	cp -r "$dir/starter" "$dir/broken"
	mkdir "$dir/deck"
	cp "$dir"/starter/starter_{body,beamer,pdfpc,presenter_pages}.tex "$dir/deck"
	buildshiur_ok & buildshiur_errors & buildshiur_deck &
	wait
}
build() { TEXINPUTS="$repo//:" "$repo/scripts/buildshiur" "$@"; }
buildshiur_ok() {
	local status=0 report strays
	report=$(build "$out/starter/starter") || status=$?
	strays=$(cd "$out/starter/starter" && ls | grep -v -e '\.tex$' -e '\.pdf$' -e '^build$')
	if ((status)) || [[ -n $strays ]]; then
		echo "FAIL buildshiur: exit $status, stray files: $strays"$'\n'"$report"
	else
		echo "ok scripts/buildshiur"
	fi
}
# an unknown command in the body
buildshiur_errors() {
	local status=0 report wrappers slidenotes=2  # these two need the deck, which fails
	sed -i 's/^\\maketitle$/&\n\\nosuchcommand/' "$out/starter/broken/starter_body.tex"
	report=$(build "$out/starter/broken") || status=$?
	wrappers=$(grep -l 'input{starter_body}' "$out"/starter/broken/*.tex | wc -l)
	if ((status == 1)) && (($(grep -c '^FAIL .*starter_body.tex:[0-9]*: Undefined control sequence. \\nosuchcommand' <<<"$report") == wrappers - slidenotes)) &&
		(($(grep -c "^FAIL .*it needs starter_beamer.tex, which didn't build" <<<"$report") == slidenotes)); then
		echo "ok scripts/buildshiur, errors"
	else
		echo "FAIL buildshiur, errors: exit $status"$'\n'"$report"
	fi
}
# slide 2 too full, a source with breaks that don't match, a damaged .aux in build/ and another next to the wrapper; then --clean
buildshiur_deck() {
	local status=0 report dir=$out/starter/deck
	sed -i 's/^\\maketitle$/&\n\\begin{frame}\\rule{1pt}{1.2\\textheight}\\end{frame}\n\\begin{mekor}\\begin{mekorlang}{hebrew}{א}א \\mekorbreak ב \\mekorbreak ג\\end{mekorlang}\\begin{mekorlang}{english}{A}a \\mekorbreak b\\end{mekorlang}\\end{mekor}/' "$dir/starter_body.tex"
	mkdir "$dir/build"
	printf '\\relax\n\\@writef' | tee "$dir/build/starter_beamer.aux" >"$dir/starter_beamer.aux"
	report=$(build --clean "$dir") || status=$?
	if ((status == 0)) && grep -q 'started afresh' <<<"$report" && grep -q '^WARNING: 2 things' <<<"$report" &&
		grep -q '^  starter_beamer: source 1 (ends at line [0-9]*) has 2 slide breaks in Hebrew but 1 in English$' <<<"$report" &&
		[[ $(grep 'too full' <<<"$report") = *'slide 2 is'*'(ends at line '* ]] && [[ ! -e $dir/build ]] &&
		[[ -e $dir/starter_pdfpc.pdf && -e $dir/starter_presenter_pages.pdf ]]; then
		echo "ok scripts/buildshiur, deck"
	else
		echo "FAIL buildshiur, deck: exit $status"$'\n'"$report"
	fi
}

mapfile -t list < <(docs "$@")
((${#list[@]})) || { echo "no documents match" >&2; exit 2; }
mkdir -p "$out"
start=$SECONDS
others=() starters=()
for doc in "${list[@]}"; do
	if [[ $doc = "$out"/starter/* ]]; then starters+=("$doc"); else others+=("$doc"); fi
done
# buildshiur compiles the starter alongside the other documents; its versions are checked after
if ((${#starters[@]})); then
	buildshiur >"$out/buildshiur.txt" &
	builder=$!
	list+=(buildshiur buildshiur buildshiur)  # its three result lines
fi
results=
((${#others[@]})) &&
	results=$(printf '%s\0' "${others[@]}" | xargs -0 -n1 -P "$(nproc)" bash -c 'one "$1"' _)
if ((${#starters[@]})); then
	wait "$builder"
	results+=$'\n'$(cat "$out/buildshiur.txt")
	results+=$'\n'$(printf '%s\0' "${starters[@]}" | xargs -0 -n1 -P "$(nproc)" bash -c 'one "$1"' _)
fi
results=$(sort <<<"$results" | sed '/^$/d')
echo "$results" | grep -v '^ok ' || true
passed=$(grep -c '^ok ' <<<"$results")
echo "$passed of ${#list[@]} passed ($((SECONDS - start)) s)"
((passed == ${#list[@]}))
