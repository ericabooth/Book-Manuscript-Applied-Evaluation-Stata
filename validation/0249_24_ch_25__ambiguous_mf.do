* ----------------------------------------------------------------------------
* Validation script 0249: 24_ch_25__ambiguous_mf
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 591 (Chapter 6)
* Variant: table: incm incf -> will not guess; asks you to rename the columns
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
ssc install reshapehelper, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
clear
input id kids incm incf
1 0 5000 5500
2 1 2000 2200
3 2 3000 2000
end
capture log close rhamb
log using "rhamb.log", text replace name(rhamb)

* ==================== The block as printed =========================
reshapehelper

* ==================== Checks on what the text says =================
local c "`r(cmd)'"
capture log close rhamb
mata: _ll = cat("rhamb.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"could not settle"') > 0))
assert `_ok0'
mata: st_local("_ok1", strofreal(strpos(_lt, `"rename to a consistent pattern"') > 0))
assert `_ok1'
assert "`c'" == ""

display as result "VALIDATION PASSED: 24_ch_25__ambiguous_mf"
