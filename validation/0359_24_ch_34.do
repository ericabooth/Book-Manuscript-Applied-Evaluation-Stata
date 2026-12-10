* ----------------------------------------------------------------------------
* Validation script 0359: 24_ch_34
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 913 (Chapter 6)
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
set seed 20260704
keep idcode year ln_wage hours tenure union wks_ue msp
sample 200, count
misstable patterns ln_wage hours ///
    tenure union wks_ue msp, frequency

* ==================== Checks on what the text says =================
assert _N == 200
count if missing(ln_wage, hours, tenure, union, wks_ue, msp)
assert r(N) == 108
count if missing(union)
assert r(N) == 60
count if missing(wks_ue)
assert r(N) == 46
count if missing(hours)
assert r(N) == 2
count if missing(tenure)
assert r(N) == 2
count if missing(ln_wage) | missing(msp)
assert r(N) == 0

display as result "VALIDATION PASSED: 24_ch_34"
