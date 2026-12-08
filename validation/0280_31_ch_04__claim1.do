* ----------------------------------------------------------------------------
* Validation script 0280: 31_ch_04__claim1
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 108 (Chapter 7)
* Claim: margin note: [pweight=] gets the point estimate right; its SE ignores
* strata and PSUs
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
* -- earlier block 31_ch_04 (31_ch07.tex:108)
webuse nhanes2f, clear
mean highbp
svyset psuid [pweight=finalwgt], strata(stratid)
svy: mean highbp

* ==================== The block as printed =========================
mean highbp [pweight=finalwgt]

* ==================== Checks on what the text says =================
local b1 = _b[highbp]
local s1 = _se[highbp]
quietly svy: mean highbp
assert reldif(`b1', _b[highbp]) < 1e-8
assert abs(_b[highbp] - .3687) < .00005
assert _se[highbp] > 2*`s1'
di "pweight se = " `s1' "   svy se = " _se[highbp]

display as result "VALIDATION PASSED: 31_ch_04__claim1"
