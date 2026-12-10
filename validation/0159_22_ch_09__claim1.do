* ----------------------------------------------------------------------------
* Validation script 0159: 22_ch_09__claim1
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 279 (Chapter 4)
* Claim: margin: Stata's import excel reads the .xls format of Excel 97 to
* 2003; try the locale() option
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
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* ==================== The block as printed =========================
* margin: import excel reads the legacy .xls format and takes locale()
sysuse auto, clear
export excel using "legacy.xls", firstrow(variables) replace
import excel using "legacy.xls", firstrow clear locale("UTF-8")

* ==================== Checks on what the text says =================
assert _N == 74
confirm variable make price mpg

display as result "VALIDATION PASSED: 22_ch_09__claim1"
