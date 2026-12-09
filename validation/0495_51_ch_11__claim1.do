* ----------------------------------------------------------------------------
* Validation script 0495: 51_ch_11__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 343 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): text: union share among 1,878
* recorded workers (368 missing)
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
quietly summarize union

* ==================== Checks on what the text says =================
assert _N == 2246 & r(N) == 1878
assert abs(r(mean) - .2455) < .00005

display as result "VALIDATION PASSED: 51_ch_11__claim1"
