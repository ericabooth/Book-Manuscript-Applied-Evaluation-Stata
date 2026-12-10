* ----------------------------------------------------------------------------
* Validation script 0622: 51_ch_11
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 351 (Chapter 13)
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* ==================== The block as printed =========================
sysuse nlsw88, clear
tempname h
postfile `h' str12 id double value ///
    using claims_values, replace
quietly regress wage grade tenure
post `h' ("b_grade") (_b[grade])
post `h' ("b_tenure") (_b[tenure])
postclose `h'

* ==================== Checks on what the text says =================
use claims_values, clear
assert _N == 2
assert id[1] == "b_grade" & abs(value[1] - 0.7043) < 0.00005
assert id[2] == "b_tenure" & abs(value[2] - 0.1471) < 0.00005

display as result "VALIDATION PASSED: 51_ch_11"
