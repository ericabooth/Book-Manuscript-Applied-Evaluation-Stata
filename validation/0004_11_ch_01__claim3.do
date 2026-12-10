* ----------------------------------------------------------------------------
* Validation script 0004: 11_ch_01__claim3
* Book: LaTeXBookCode/src/chapters/11_ch01.tex, line 85 (Chapter 1)
* Claim: margin: labelbook, problems reports an unused label and labels
* identical in their first twelve characters; codebook, problems on the same
* data reports neither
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
set obs 2
gen g = _n
label define dup12 1 "Region North A" 2 "Region North B"
label define unused 1 "x"
label values g dup12
codebook, problems
labelbook, problems

* ==================== Checks on what the text says =================
* labelbook finds both problems
assert "`r(nuniq_sh)'" == "dup12" & "`r(notused)'" == "unused"
* codebook, problems on the same data reports none of them
codebook, problems
foreach x in cons labelnotfound notlabeled str_type str_leading str_trailing str_embedded str_embedded0 realdate {
    assert "`r(`x')'" == ""
}

display as result "VALIDATION PASSED: 11_ch_01__claim3"
