* ----------------------------------------------------------------------------
* Validation script 0201: 24_ch_06
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 205 (Chapter 6)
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

* -- setup for this block
clear
set seed 20261205
set obs 100
generate long id = _n
expand 2
bysort id: generate int year = 2023 + _n
generate byte status = 1 + floor(3 * runiform())
generate double wage = round(20000 + 30000 * runiform())

* ==================== The block as printed =========================
* --- the rulebook: stop with a message on bad data ---
confirm numeric variable id year status wage
isid id year
assert inlist(status, 1, 2, 3)
assert wage > 0 & wage < 500000 if !missing(wage)

* ==================== Checks on what the text says =================
assert _N == 200

display as result "VALIDATION PASSED: 24_ch_06"
