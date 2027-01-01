# shiur

A LaTeX package for Jewish source sheets (*dappei mekorot*): numbered sources in Hebrew
with English translations, plus notes for the person teaching. From one file of content it
makes:

- a handout for participants (*talmid*) and one with the teacher's notes (*maggid shiur*);
- a bilingual handout and a Hebrew-only one;
- a large-print handout;
- beamer slides, with long sources split over several slides.

Each version is a small wrapper file around the shared content, so a correction made once
shows up everywhere.

The manual, [`doc/shiur-doc.pdf`](doc/shiur-doc.pdf), covers everything below in more detail; the references have their own, [`doc/mareimekomot-doc.pdf`](doc/mareimekomot-doc.pdf), and so does `teudot`, for colouring the sources of a text, [`doc/teudot-doc.pdf`](doc/teudot-doc.pdf).

## Requirements

- XeLaTeX, with a recent TeX distribution (LaTeX 2022-06 or later; developed on TeX Live 2025).
- A font with Hebrew. FreeSerif comes with TeX Live and is used if nothing better is installed.
- For Tanakh with trop (cantillation marks), a font that places trop well: **Ezra SIL**
  (`sudo apt install fonts-sil-ezra` on Debian/Ubuntu, or from
  [SIL](https://software.sil.org/ezra/)) or **Taamey Frank CLM** (from
  [Culmus](https://culmus.sourceforge.io)). General fonts tend to crowd or misplace trop, and
  the package warns when Tanakh with trop falls back to one.

## Installation

Clone the repository somewhere TeX searches, for example:

```sh
git clone https://github.com/gabrielgendleryomtov/latex-shiur.git "$(kpsewhich -var-value TEXMFHOME)/tex/latex/shiur"
```

You only ever load `shiur`: what slides need is in a second package, `shiur-slides`, which comes in by itself.

## Quick start

```latex
\documentclass[11pt]{article}
\usepackage{shiur}
\setshiurfont{hebrew}{FreeSerif}   % optional: without it, an installed font is chosen

\title{Wheat from the clouds}
\author{A. Teacher}
\date{}

\begin{document}
\maketitle

\begin{mekor}[\bavli{menachot}{69b}]   % בבלי מנחות ס״ט ע״ב / B. Menaḥot 69b
\begin{mekorlang}{hebrew}
בעי ר׳ זירא: חיטין שירדו בעבים מהו?
\end{mekorlang}
\begin{mekorlang}{english}
R. Zeira asked: ``if wheat descended in clouds, what is the law?''
\end{mekorlang}
\end{mekor}

% printed only with \usepackage[maggidshiur]{shiur}
\begin{hearah}
Why does R. Zeira ask about wheat rather than any other food?
\end{hearah}

\end{document}
```

Compile it with `xelatex` (twice, for the PDF bookmarks).

For slides, `\handoutlink{https://...}` in the preamble puts a QR code for the handout on the title slide, and
`\titleagain` repeats that slide at the end. `\iyur{file}{caption}` is a picture as a numbered source, on slides and
handouts (`slides` or `handouts` limits it to one).

## What's in the package

| | |
|---|---|
| `mekor[heading]`, `mekor*[heading]` | One numbered source; a continuation under the same number. One frame each on slides. The heading, usually a reference such as `\bavli{menachot}{69b}`, is printed over each language of the source in that language. |
| `mekorlang[subtitle]{language}{title}` | One language of a source; its own title, if given, replaces the mekor's heading. `hebrew`, `mikra` (Tanakh) and `rashi` are Hebrew, set right to left with Hebrew numerals, each in its own font. |
| `\pasuk`, `\pasuk[23]`, `\pasuk[37:18]`, `\perek{38}` | Verse numbers in Tanakh: (19), (23), (37:18), (38:1), or (יט), (כג), (לז יח), (לח א) in Hebrew. A skipped verse gets "..." first; `\pasuk*`/`\perek*` force it. |
| `\tanach` (with commentaries: `\tanach[rashi]{gen}{18:7}`; `\declarecommentary` adds more), `\bavli` (also with commentaries, and the words they open with: `\bavli[tosafot, dh=ואם תאמר, sv=ve'im tomar]{menachot}{69b}`), `\mishnah`, `\yerushalmi`, `\rambam`, `\shulchanaruch`, `\tur` (and `\beityosef`, `\darkeimoshe`, `\bach`, `\shach`, `\taz`, `\magenavraham`, `\mishnahberurah`, `\biurhalacha`, `\aruchhashulchan`; `\declaretursefer` adds more; `\shulchanaruch[rema]{oh}{128:1}` is the Rema's gloss, and these take `dh=` and `sv=` too), `\sefer` (Midrash and other works: `\sefer{tanchuma}{noach}{1}`; `\declaresefer` adds more, from a template such as `{ #T #N:#N}`), `\sham`, `\sham[rashi]`; `\taarich{24}{tevet}{5779}`, `\taarich[civil]{2019-01-01}`, `\shanah{5787}`, `\parashah{vayeshev}` | References, from the companion `mareimekomot` package, set in the language around them: `\tanach{gen}{37:18-20}` gives Genesis 37:18–20 / בראשית ל״ז, י״ח–כ׳; `\shulchanaruch{oh}{605:1}` gives Shulḥan Arukh, Oraḥ Ḥayyim 605:1 / שו״ע או״ח סי׳ תר״ה סע׳ א׳; `\sham` gives ad loc / שם; `\taarich{24}{tevet}{5779}` gives 24 Tevet 5779 / כ״ד טבת תשע״ט. Keys and command names take any usual transliteration: `menachot`, `menakhot` and `menahot` are the same, as are `\tanach` and `\tanakh`. The English printed uses ḥ for ח and kh for כ. Its own manual, `doc/mareimekomot-doc.pdf`, has the details and the full lists of names. |
| `\declareteudah{e}{red}`, `\teudah{e}`, `\teudotsetup{show=j, others=omit}` | Sources (strands) of a text, as in the documentary hypothesis, from the companion `teudot` package: mark a text once, then show every strand in its colour, some strands alone (`others=omit`, with verse numbers regenerated), or one strand with the rest invisible but keeping their space (`others=ghost`), so that versions overlay exactly. One text can carry several scholars' divisions: `\declaredivision{dh}`, `\teudah{dh=j, sh=e}`, `\teudotsetup{division=dh}`; on slides, `steps={e=The E strand, j=The J strand}` goes through one a strand at a time, and `compare={dh, sh}` puts two side by side. Names and labels can be given in both languages, `name={אלוהיסט}{Elohist}`. Load it with `\usepackage{teudot}`; it works without shiur too. |
| `\inami{frivolity}{indecency}` | Two or more readings of a word, all shown: "frivolity / indecency". |
| `\dilug` | Marks text left out with "...", in any language; never doubles up with a verse marker's or a slide break's ellipsis. |
| `\shem{key}{word}`, `\shemsetup` | Marks a name of God in Hebrew, typed as in the source, so that it can be substituted on paper to avoid genizah: `tetragrammaton` (ה׳), `adonai` (אד-ני), `el` (א-ל), `eloah` and `elohim` (ה becomes ק), `shaddai` (ש-די), `tzevaot` (צבקות), `yah` (י-ה), `ehyeh` (אהי-ה). `\shemsetup{el=2, elohim=ה>ק, shaddai=full}` changes a rule: a number is a hyphen after that letter, `x>y` a letter swapped, `full` the word as typed, anything else fixed text. Slides print names in full and everything else substitutes; the option `shemot=full` or `shemot=substitute` chooses. |
| `\etc` | Cuts a quotation short within a source: "..." in English, and in Hebrew וגו׳ in a `mikra` `mekorlang` and וכו׳ in any other (`\etc[verse]` or `\etc[text]` to choose). No space follows it. |
| `\setshiurfont{role}[options]{font}` | Choose the font for `hebrew`, `mikra` or `rashi`, with `fontspec` options. Unset roles get an installed font from a built-in list. |
| `hearah` | A note for the maggid shiur (הערה), printed only with `maggidshiur`, and never on slides (but see [Notes for slides](#notes-for-slides)). Optional argument: its language. |
| `\shekef{...}` | In a `hearah` outside the text: which slide (שקף) the note goes with from here on, by what it shows: `verse=12`, `passage=2` or `step=j` (with `teudot`), or `slide=last`. |
| `\mekorbreak`, `\mekorbreak*` | Split a source over several slides, with or without an ellipsis at the cut. Handouts ignore it. Each language needs the same number: LaTeX warns if they differ. With the option `autobreak`, slides that are too full are split by themselves. |
| `\iftranslations{bilingual}{Hebrew-only}` | Text for just one of the two versions. |
| `\attribution{who}{where}{when}`, `\attribution{key}`, `\declareauthor` | "who, where, when", leaving out empty parts; or an author declared once with `\declareauthor[born=1895, died=1986, place=New York]{feinstein}{...}{R. Moshe Feinstein}`, in each language. A work declared with its author (`\declaresefer[author=feinstein, ...]`), or a built-in one not called by its author's name (the Mishnah Berurah, but not the Ritva), gives the author under a source's heading by itself, and a subtitle starting with `+` is added to it (once per work on a handout, and on the first slide of each source, as with any subtitle; `\noattribution` in a `mekor` leaves it out there, and the option `attribution=off` everywhere). A lone year gives both years it overlaps in the other calendar (5670 is 1909–10 in English); a full date, `{1}{kislev}{5611}` or `1850-11-05`, settles it, and `c. 1290` is about that year in both. |
| `\mareimekomotsetup{transliteration=ch}`, `\transliterate{berachot}{Brachos}` | How ח and כ are written in the English names printed: `academic` (Menaḥot, Berakhot; the default), `ch` (Menachot, Berachot) or `h` (Menahot, Berakhot), or each letter with `chet=` and `chaf=`; and the spelling of a single name. |
| `\hdot`, `\Hdot`, `\sectionsymbol`, `\LORD`, `\YHWH`, `boxedtext` | ḥ, Ḥ, §, the name of God in small capitals as English Bibles print it, or as Y with small capitals HWH (in any font), and text in a box. |

### Fonts

Hebrew has three roles, used as the language of a source or note: `hebrew` for most text,
`mikra` for Tanakh, and `rashi` for Rashi script. Each can have its own font:

```latex
\setshiurfont{hebrew}{Frank Ruehl CLM}
\setshiurfont{mikra}{Taamey Frank CLM}
\setshiurfont{rashi}{Noto Rashi Hebrew}
```

See [`doc/shiur-fonts.pdf`](doc/shiur-fonts.pdf) for a sample sheet using all three.
A role left unset uses the first installed font from a list (for `mikra`: Taamey Frank CLM,
Taamey David CLM, Ezra SIL, SBL Hebrew, Keter YG), then the `hebrew` font, and finally
FreeSerif. Documents that define `\hebrewfont` themselves keep it.

### Options

| Option | Effect |
|---|---|
| `talmid` (default) | Leave out the notes. |
| `maggidshiur` | Print the notes. |
| `slidenotes=screen`, `slidenotes=paper`, with `deck=NAME` | Make a document of the slides of `NAME.pdf` with their notes: see [Notes for slides](#notes-for-slides). |
| `translations=false` | Leave out English translations of Hebrew sources. Sources written in English stay. |
| `sidebyside`, `sidebyside=slides`, `sidebyside=handouts` | Put each Hebrew text and its translation side by side in two columns. For one source, `\sidebyside` or `\aboveandbelow` inside its `mekor`. |
| `autobreak` | Split sources that are too long for a slide by themselves, at the same place in each language. For one source, `\autobreak` or `\noautobreak` inside its `mekor`. |
| `accessible`, `accessible=20pt` | Large-print handout: 18pt (or the given size), unjustified. Slides are unchanged. |

### One body, several versions

Put the content in a body file and give each version a wrapper:

```latex
% sheet_hebrew.tex
\PassOptionsToPackage{translations=false}{shiur}
\input{sheet_body}
```

To make slides from the same body, the handout wrapper loads `beamerarticle` before `shiur`,
and the slide wrapper uses `\documentclass{beamer}`. The body can then use
`\mode<presentation>{...}` and `\mode<article>{...}` for material that belongs to only one
of them. The manual has a complete example.

### Notes for slides

The slides everyone sees leave out the notes, but a separate document can put the two together,
from the same body: each page of the finished slides with the notes that go with it. With
`slidenotes=screen` the notes are beside the slide, for a program such as
[pdfpc](https://pdfpc.github.io), which shows the slide on the projector and the notes on your own
screen; with `slidenotes=paper` they are under it, a page for each slide, to print. Notes too long
for one page run on to another with the same slide.

```latex
\documentclass[11pt]{article}
\usepackage{beamerarticle}
\usepackage[slidenotes=screen, deck=wheat_beamer]{shiur}
\input{wheat_body}
```

Compile the slides first (`buildshiur` does), and present with `pdfpc --notes=right wheat_pdfpc.pdf`.
A `hearah` inside a source's text goes with the slide that part of the text is on, however the
slides are divided; handouts print it after the source. Any other goes with the first slide of its
source, or of the source or frame before it, unless `\shekef` says otherwise. Slides print the names of God in full, so for paper the slides are needed
again with `shemot=substitute`; `buildshiur` makes them by itself.

### Starting a new shiur

`scripts/newshiur NAME` starts a new shiur this way: a folder with `NAME_body.tex` and wrappers
for the participants' handout, the presenter's notes, the slides, and the slides with notes for
pdfpc, plus, with `--hebrew-only`, `--large-print` and `--presenter-pages` (the slides with notes
to print), those versions too. The title, author and Hebrew font go
at the top of the body, before `\begin{document}`, so they are set once for every version.
`scripts/newshiur --help` lists its options.

`scripts/buildshiur [FOLDER]` then compiles every version at once, each as many times as it
needs, and prints `ok` or the first error, with its file and line, for each. At the
end it lists things to check: slides whose text runs off the bottom, sources whose languages have
different numbers of slide breaks, and missing characters. The PDFs go next to the versions' files, and the auxiliary
files (`.aux`, `.log` and so on) in a folder called `build`, which can be deleted at any time;
`--clean` deletes them afterwards. Both scripts run on Linux and macOS, and on Windows in Git Bash
or WSL.

```sh
scripts/newshiur --title "Wheat from the clouds" --author "A. Teacher" wheat
scripts/buildshiur wheat
```

To avoid typing your name and font every time, set them as environment variables, which the
script uses as its defaults. Add these lines to your shell's startup file (`~/.bashrc` for
bash, `~/.zshrc` for zsh, the default on macOS), then open a new terminal:

```sh
export SHIUR_AUTHOR="A. Teacher"
export SHIUR_HEBREW_FONT="Taamey Frank CLM"
```

To run them as plain `newshiur` and `buildshiur` from anywhere, link them into a folder on your
`PATH`, for example:

```sh
for s in newshiur buildshiur; do
	ln -s "$(kpsewhich -var-value TEXMFHOME)/tex/latex/shiur/scripts/$s" ~/.local/bin/$s
done
```

## Wishlist

Ideas for later versions, not yet planned in detail:

- **A written-up prose version** of a shiur, made from the same body as its sheet and slides.
- **A package for liturgy booklets** (a brit, selichot): stage directions for the leader and
  congregation, standing and the ark, the divine name (יְיָ, ה׳, LORD), and Hebrew
  with its translation.

## Tests

`tests/run.sh` compiles the test cases in `tests/cases`, the examples in `tests/examples` and a
fresh shiur from `newshiur` (with `buildshiur`) against the working copy of the package, and checks that each builds with no error or missing
character. Each test case also states, in `%!` comment lines, text its PDF must or must not
contain (`tests/check.py` explains the forms). `tests/run.sh pasuk` runs only the files whose
names contain "pasuk". It needs Python 3 and `pdftotext`. A bug fix should come with a small
test case that would have caught it.

## Licence

Copyright 2023–2026 Gabriel Gendler Yom-Tov. Distributed under the
[LaTeX Project Public License](LICENSE), version 1.3c or later.

Contact: shiurtex@thm.mozmail.com

Much of version 2 was developed with [Claude Code](https://claude.com/claude-code).
