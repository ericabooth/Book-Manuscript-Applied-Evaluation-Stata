* ----------------------------------------------------------------------------
* Validation script 0473: 51_ch_02a
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 102 (Chapter 13)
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
* once, when the raw data arrive
sysuse nlsw88, clear
datasignature set, saving(raw_nlsw88)

* 000_guard.do  (the control file runs it first)
sysuse nlsw88, clear
datasignature confirm using raw_nlsw88

* ==================== Checks on what the text says =================
replace wage = wage + 1 in 1
capture noisily datasignature confirm using raw_nlsw88
assert _rc == 9
sysuse nlsw88, clear
rename wage hourly
capture noisily datasignature confirm using raw_nlsw88
assert _rc == 9

display as result "VALIDATION PASSED: 51_ch_02a"
