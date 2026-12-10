* ----------------------------------------------------------------------------
* Validation script 0729: 53_ch_06a__claim4
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 265 (Chapter 15)
* Claim: text (margin note): under varabbrev on, confirm variable w12 matched
* w12_lb as an abbreviation; the exact option fixed the test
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

* ==================== The block as printed =========================
local va = c(varabbrev)
clear
set obs 1
gen w12_lb = 1
set varabbrev on
capture confirm variable w12
assert _rc == 0
capture confirm variable w12, exact
assert _rc == 111
set varabbrev off
capture confirm variable w12
assert _rc == 111
set varabbrev `va'

display as result "VALIDATION PASSED: 53_ch_06a__claim4"
