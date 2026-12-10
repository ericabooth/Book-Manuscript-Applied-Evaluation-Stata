* ----------------------------------------------------------------------------
* Validation script 0394: 31_ch_19__claim1
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 512 (Chapter 7)
* Claim: margin: 'For random-slope models its summary ignores covariances and
* is only an approximation, so read the package's output note'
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

* Packages this block uses, installed into the empty folder above
net install hlmr2, from("https://raw.githubusercontent.com/ericabooth/hlmr2-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
sysuse nlsw88, clear
capture log close hlslope
log using "hlslope.log", text replace name(hlslope)

* ==================== The block as printed =========================
mixed wage grade age || industry: grade
hlmr2

* ==================== Checks on what the text says =================
capture log close hlslope
mata: _ll = cat("hlslope.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"random slopes"') > 0))
assert `_ok0'
mata: st_local("_ok1", strofreal(strpos(_lt, `"approximation"') > 0))
assert `_ok1'

display as result "VALIDATION PASSED: 31_ch_19__claim1"
