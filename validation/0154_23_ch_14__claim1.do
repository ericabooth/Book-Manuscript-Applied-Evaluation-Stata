* ----------------------------------------------------------------------------
* Validation script 0154: 23_ch_14__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 403 (Chapter 5)
* Claim: text: loebias requires a recorded attempts variable with at least
* three levels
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


* -- setup for this block
clear
set seed 20260704
set obs 900
gen byte attempts = 1 + floor(3*runiform())
gen byte engaged  = runiform() < (0.60 - 0.15*(attempts==3))
adopath ++ "$BOOKROOT/code/loebias"

* ==================== The block as printed =========================
* The text says this block stops with r(198).
capture noisily {
replace attempts = 2 if attempts == 3
loebias engaged, attempts(attempts)
}
assert _rc == 198
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 23_ch_14__claim1"
