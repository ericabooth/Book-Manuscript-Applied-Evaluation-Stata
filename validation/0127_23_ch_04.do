* ----------------------------------------------------------------------------
* Validation script 0127: 23_ch_04
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 75 (Chapter 5)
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
clear
set seed 20260704
set obs 48
egen site = seq(), block(6)      // 8 sites
bysort site: gen week = _n       // 6 weeks each
gen rate = 70 + rnormal(0, 6)    // target 70%
replace rate = rate - 14 if inlist(site,3,6) & week>=4
replace rate = min(max(rate,0),100)

* ==================== Checks on what the text says =================
assert _N == 48
forvalues s = 1/8 {
    count if site == `s'
    assert r(N) == 6
}
assert inrange(week, 1, 6)
assert inrange(rate, 0, 100)

display as result "VALIDATION PASSED: 23_ch_04"
