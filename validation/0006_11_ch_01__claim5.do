* ----------------------------------------------------------------------------
* Validation script 0006: 11_ch_01__claim5
* Book: LaTeXBookCode/src/chapters/11_ch01.tex, line 85 (Chapter 1)
* Claim: prose claim (audit 2026-12-05): Margin: labelbook, problems catches
* duplicate and unused labels that codebook, problems misses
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
global figures "$VALDIR/figures"
capture mkdir "$figures"

* ==================== The block as printed =========================
clear
set obs 3
gen g = _n
label define dup12 1 "Region North A" 2 "Region North B"
label define unused 1 "x"
label values g dup12
labelbook, problems

* ==================== Checks on what the text says =================
assert "`r(notused)'" == "dup12 unused" | strpos("`r(notused)'","unused")
assert "`r(nuniq_sh)'" == "dup12"

display as result "VALIDATION PASSED: 11_ch_01__claim5"
