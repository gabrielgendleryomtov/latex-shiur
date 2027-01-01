# mareimekomot

Version 1.3.1, 2027-01-01

References (מראי מקומות) to Tanakh, Talmud, halakhah, Midrash and later works, for LaTeX documents
in Hebrew, English or both. A reference is written once and comes out in the language of the text
around it:

| Command | In English | In Hebrew |
|---|---|---|
| `\tanach{gen}{37:18-20}` | Genesis 37:18–20 | בראשית ל״ז, י״ח–כ׳ |
| `\bavli{menachot}{69b}` | B. Menaḥot 69b | בבלי מנחות ס״ט ע״ב |
| `\shulchanaruch{oh}{605:1}` | Shulḥan Arukh, Oraḥ Ḥayyim 605:1 | שו״ע או״ח סי׳ תר״ה סע׳ א׳ |

It also has commentaries, authors with their dates, and Hebrew dates. Names can be typed in any
usual spelling, the transliteration printed can be changed, and you can declare works of your own.

## Use

    \documentclass{article}
    \usepackage{polyglossia}
    \setdefaultlanguage{english}
    \setotherlanguage{hebrew}
    \newfontfamily{\hebrewfont}{FreeSerif}[Script=Hebrew]
    \usepackage{mareimekomot}
    \begin{document}
    \bavli{menachot}{69b} is \texthebrew{\bavli{menachot}{69b}}.
    \end{document}

It needs XeLaTeX or LuaLaTeX, and LaTeX from June 2022 or later. For Hebrew it needs `polyglossia`
and any font with Hebrew letters; without them, references come out in English.
FreeSerif comes with TeX Live, but a font made for Hebrew, such as Taamey Frank CLM, looks much better;
the manual suggests some.

The manual is `mareimekomot-doc.pdf`.

## Author and licence

Gabriel Gendler Yom-Tov, shiurtex@thm.mozmail.com

Copyright 2023–2027 Gabriel Gendler Yom-Tov. This work may be distributed and/or modified under
the conditions of the LaTeX Project Public License, version 1.3c or later
(https://www.latex-project.org/lppl.txt). It has the maintenance status "maintained"; the Current
Maintainer is Gabriel Gendler Yom-Tov.

Development and bug reports: https://github.com/gabrielgendleryomtov/latex-shiur
