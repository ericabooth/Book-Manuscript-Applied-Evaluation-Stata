* ----------------------------------------------------------------------------
* Validation script 0241: 24_ch_25__capital_S
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 589 (Chapter 6)
* Variant: text: a stray capital passes the dry run and the after box reports
* 6 rows, not 9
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
input int site served2021 Served2022 served2023
101 120 145 168
102  90 110 132
103 210 205 240
end
capture log close rhcap
log using "rhcap.log", text replace name(rhcap)

* ==================== The block as printed =========================
reshapehelper

* ==================== Checks on what the text says =================
local c "`r(cmd)'"
capture log close rhcap
mata: _ll = cat("rhcap.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"AFTER (long): 6 obs"') > 0))
assert `_ok0'
assert "`c'" == "reshape long served, i(site) j(year)"

display as result "VALIDATION PASSED: 24_ch_25__capital_S"
