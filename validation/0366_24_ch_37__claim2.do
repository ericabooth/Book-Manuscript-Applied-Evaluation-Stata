* ----------------------------------------------------------------------------
* Validation script 0366: 24_ch_37__claim2
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 999 (Chapter 6)
* Claim: text: append with force replaces a text variable with missing values;
* destring repairs it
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
* -- earlier block 24_ch_37 (24_ch06.tex:999)
webuse nlswork, clear
tabstat ln_wage hours union if year <= 75, ///
    by(year) statistics(n) nototal

* ==================== The block as printed =========================
tostring hours, replace
keep if year == 71
tempfile t
save `t'
webuse nlswork, clear
keep if year == 70
append using `t', force

* ==================== Checks on what the text says =================
count if year == 71 & !missing(hours)
assert r(N) == 0
use `t', clear
destring hours, replace
count if !missing(hours)
assert r(N) == 1851

display as result "VALIDATION PASSED: 24_ch_37__claim2"
