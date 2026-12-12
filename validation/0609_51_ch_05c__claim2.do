* ----------------------------------------------------------------------------
* Validation script 0609: 51_ch_05c__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 209 (Chapter 13)
* Claim: text: wages run from about $1 to $41; inrange() is 0 for a missing
* value and for a value above 50; Stata treats a missing value as larger than
* any number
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
summarize wage

* ==================== Checks on what the text says =================
assert r(min) > 1 & r(min) < 1.5
assert r(max) > 40.5 & r(max) < 41.5
assert inrange(., 1, 50) == 0 & inrange(51, 1, 50) == 0
assert . > 1e300 & . > c(maxdouble)

display as result "VALIDATION PASSED: 51_ch_05c__claim2"
