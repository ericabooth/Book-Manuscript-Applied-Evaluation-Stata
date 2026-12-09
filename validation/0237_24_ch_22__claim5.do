* ----------------------------------------------------------------------------
* Validation script 0237: 24_ch_22__claim5
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 537 (Chapter 6)
* Claim: Exercise 4 and margin note: reshape halts on a nonunique i-j pair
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
capture log close ex4
log using "ex4.log", text replace name(ex4)

* ==================== The block as printed =========================
* The text says this block stops with r(9).
capture noisily {
webuse nlswork, clear
keep idcode year ln_wage
expand 2 in 1
reshape wide ln_wage, i(idcode) j(year)
}
assert _rc == 9
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
capture log close ex4
mata: _ll = cat("ex4.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"values of variable year not unique within idcode"') > 0))
assert `_ok0'

display as result "VALIDATION PASSED: 24_ch_22__claim5"
