* ----------------------------------------------------------------------------
* Validation script 0507: 43_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 64 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): text: for e=0.02 and n=200,
* 1-0.98^200 = 0.9824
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
global output "$VALDIR/output"
capture mkdir "$output"

* ==================== The block as printed =========================
display 1 - 0.98^200

* ==================== Checks on what the text says =================
assert abs((1 - 0.98^200) - .9824) < .00005

display as result "VALIDATION PASSED: 43_ch_01__claim1"
