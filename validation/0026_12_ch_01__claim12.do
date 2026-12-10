* ----------------------------------------------------------------------------
* Validation script 0026: 12_ch_01__claim12
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 55 (Chapter 2)
* Claim: prose claim (audit 2026-12-05): Text: copying only gtools.ado leaves
* gcollapse unrecognized
* Run with _runall.do or run_all.sh, which start this file in a new empty
* folder and set BOOKROOT to the book repository. The script passes only
* if it reaches its last line.
* ----------------------------------------------------------------------------
clear all
set more off
set varabbrev off
local bookroot : env BOOKROOT
if `"`bookroot'"' == "" {
    display as error "set the environment variable BOOKROOT to the book repository folder"
    exit 198
}
global BOOKROOT `"`bookroot'"'
global VALDIR `"`c(pwd)'"'
global VAL_BLKRC 0
* A new, empty package folder for this run only
capture mkdir "$VALDIR/ado"
capture mkdir "$VALDIR/ado/plus"
capture mkdir "$VALDIR/ado/personal"
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
sysdir set OLDPLACE "$VALDIR/ado/"
local py : env VALIDATION_PYTHON
if `"`py'"' != "" & c(stata_version) < 17 capture python set exec `"`py'"'

* Packages this block uses, installed into the empty folder above
ssc install gtools, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
mkdir "$VALDIR/stash"
mkdir "$VALDIR/emptyplus"
findfile gtools.ado
copy "`r(fn)'" "$VALDIR/stash/gtools.ado"

* ==================== The block as printed =========================
* The text says this block stops with r(111).
capture noisily {
sysdir set PLUS "$VALDIR/emptyplus/"
adopath ++ "$VALDIR/stash"
which gcollapse
}
assert _rc == 111
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 12_ch_01__claim12"
