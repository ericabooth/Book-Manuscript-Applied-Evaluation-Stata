* ----------------------------------------------------------------------------
* Validation script 0364: 24_ch_37
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 999 (Chapter 6)
* Runs the block as printed, then checks the text's claims about it.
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
webuse nlswork, clear
tabstat ln_wage hours union if year <= 75, ///
    by(year) statistics(n) nototal

* ==================== Checks on what the text says =================
count if inlist(year, 68, 69, 75)
assert r(N) == 4748
assert missing(union) if inlist(year, 68, 69, 75)
levelsof year if year <= 75
assert r(r) == 7

display as result "VALIDATION PASSED: 24_ch_37"
