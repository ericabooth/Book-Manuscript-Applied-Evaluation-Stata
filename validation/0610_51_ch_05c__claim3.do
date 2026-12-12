* ----------------------------------------------------------------------------
* Validation script 0610: 51_ch_05c__claim3
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 209 (Chapter 13)
* Claim: text: the Stopped column gives r(459) from isid, r(9) from a false
* assert, r(109) from comparing a string with a number, and r(111) from a
* variable that does not exist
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
expand 2 in 1
capture isid idcode
assert _rc == 459
sysuse nlsw88, clear
tostring wage, replace force
capture assert wage > 0
assert _rc == 109
sysuse nlsw88, clear
drop wage
capture assert wage > 0
assert _rc == 111
capture assert 1 == 0
assert _rc == 9

display as result "VALIDATION PASSED: 51_ch_05c__claim3"
