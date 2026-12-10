* ----------------------------------------------------------------------------
* Validation script 0329: 24_ch_25__dup_site_year
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 592 (Chapter 6)
* Variant: table: two site 102 rows in 2021; given i() and j(), counts the
* clashes and lists the ways out (drop, average, or add a variable to i()),
* called as ch06_reshapehelper.do line 56 calls it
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
input int site int year served
101 2021 120
101 2022 145
102 2021  90
102 2021  90
102 2022 110
end
capture log close rhdup
log using "rhdup.log", text replace name(rhdup)

* ==================== The block as printed =========================
reshapehelper, to(wide) i(site) j(year)

* ==================== Checks on what the text says =================
count if site == 102 & year == 2021
assert r(N) == 2
capture log close rhdup
mata: _ll = cat("rhdup.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"2 sample rows share the same (i, j)"') > 0))
assert `_ok0'
mata: st_local("_ok1", strofreal(strpos(_lt, `"drop true duplicates"') > 0))
assert `_ok1'
mata: st_local("_ok2", strofreal(strpos(_lt, `"collapse repeated measures"') > 0))
assert `_ok2'
mata: st_local("_ok3", strofreal(strpos(_lt, `"add the distinguishing variable to i("') > 0))
assert `_ok3'

display as result "VALIDATION PASSED: 24_ch_25__dup_site_year"
