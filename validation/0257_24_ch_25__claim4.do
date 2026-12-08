* ----------------------------------------------------------------------------
* Validation script 0257: 24_ch_25__claim4
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 589 (Chapter 6)
* Claim: box: the package's GitHub repository has example_reshapehelper.do,
* which works through seventeen scenarios (checked in the local clone of that
* repository; no network)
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

* ==================== The block as printed =========================
copy "https://raw.githubusercontent.com/ericabooth/reshapehelper-stata-public/main/example_reshapehelper.do" "$VALDIR/example_reshapehelper.do", replace
local ex "$VALDIR/example_reshapehelper.do"
confirm file "`ex'"
mata: _l = cat(st_local("ex")); _n = 0; for (_i = 1; _i <= rows(_l); _i++) _n = _n + (substr(_l[_i], 1, 7) == "* TIER "); st_numscalar("_ntier", _n)
display _ntier
assert _ntier == 17

display as result "VALIDATION PASSED: 24_ch_25__claim4"
