* ----------------------------------------------------------------------------
* Validation script 0365: 31_ch_04
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 108 (Chapter 7)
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
webuse nhanes2f, clear
mean highbp
svyset psuid [pweight=finalwgt], strata(stratid)
svy: mean highbp

* ==================== Checks on what the text says =================
* text: older adults, who were oversampled, have more hypertension
quietly summarize highbp if age >= 60
local _old = r(mean)
quietly summarize highbp if age < 60
assert `_old' > r(mean)
quietly correlate highbp age
assert r(rho) > 0
assert abs(_b[highbp] - .3687) < .00005 & e(N) == 10337
local w = _b[highbp]
quietly mean highbp
assert abs(_b[highbp] - .4229) < .00005 & e(N) == 10337
assert abs((`w' - _b[highbp]) - (-0.054)) < .0005
quietly mean age
local ua = _b[age]
quietly svy: mean age
local wa = _b[age]
assert abs(`ua' - 47.56) < .005 & abs(`wa' - 42.24) < .005
assert abs((`wa' - `ua') - (-5.33)) < .005

display as result "VALIDATION PASSED: 31_ch_04"
