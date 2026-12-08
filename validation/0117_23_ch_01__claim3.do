* ----------------------------------------------------------------------------
* Validation script 0117: 23_ch_01__claim3
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 22 (Chapter 5)
* Claim: margin: Stata's own commands, such as xtset, keep their settings in
* characteristics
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


* ==================== The block as printed =========================
clear
set obs 4
gen id = ceil(_n/2)
gen t = mod(_n - 1, 2) + 1
xtset id t
char list _dta[]

* ==================== Checks on what the text says =================
assert "`: char _dta[_TSpanel]'" == "id" & "`: char _dta[_TStvar]'" == "t"

display as result "VALIDATION PASSED: 23_ch_01__claim3"
