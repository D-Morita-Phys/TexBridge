#!/usr/bin/env perl
# change directory to the location of the source file
$do_cd = 1;

# LaTeX
$latex = 'uplatex -synctex=1 -halt-on-error -file-line-error %O %S';
# Allow the full thesis to settle citations, contents, and lists of figures/tables.
$max_repeat = 6;

# BibTeX (upbibtex for Japanese support - DO NOT use biber with uplatex)
$bibtex = 'upbibtex %O %S';
# Resolve chapter-relative bibliography paths from the source directory, even
# when auxiliary files are written to a separate output directory.
$bibtex_fudge = 0;

# index
$makeindex = 'mendex %O -o %D %S';

# DVI / PDF
$dvipdf = 'dvipdfmx %O -o %D %S';
$pdf_mode = 3;

# preview
$pvc_view_file_via_temporary = 0;
if ($^O eq 'linux') {
    $dvi_previewer = "xdg-open %S";
    $pdf_previewer = "xdg-open %S";
} elsif ($^O eq 'darwin') {
    $dvi_previewer = "open %S";
    $pdf_previewer = "open %S";
} else {
    $dvi_previewer = "start %S";
    $pdf_previewer = "start %S";
}

