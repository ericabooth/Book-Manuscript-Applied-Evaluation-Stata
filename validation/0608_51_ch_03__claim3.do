* ----------------------------------------------------------------------------
* Validation script 0608: 51_ch_03__claim3
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 137 (Chapter 13)
* Claim: text: a missing value counts as larger than any number, so wage < 5
* alone codes a missing wage as 0; the printed if !missing(wage) keeps it
* missing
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* ==================== The block as printed =========================
sysuse nlsw88, clear
replace wage = . in 1
gen byte below = wage < 5
gen byte above = wage > 5
gen byte lowpay = wage < 5 if !missing(wage) // LLM's step

* ==================== Checks on what the text says =================
assert below[1] == 0 & above[1] == 1 & missing(lowpay[1])

display as result "VALIDATION PASSED: 51_ch_03__claim3"
