* ----------------------------------------------------------------------------
* Validation script 0347: 24_ch_27__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 685 (Chapter 6)
* Claim: text: xttrans wq prints the same table and pairs each row with the
* next recorded observation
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
webuse nlswork, clear
xtset idcode year
xtile wq = ln_wage, nq(4)
bysort idcode (year): gen wq_next = wq[_n+1]
quietly tab wq wq_next
local npairs = r(N)
capture log close xtt
log using "xtt.log", text replace name(xtt)

* ==================== The block as printed =========================
xttrans wq

* ==================== Checks on what the text says =================
local nt = r(n_trans)
capture log close xtt
mata: _ll = cat("xtt.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"61.19 26.49 8.70 3.62 | 100.00"') > 0))
assert `_ok0'
mata: st_local("_ok1", strofreal(strpos(_lt, `"20.44 49.51 25.01 5.03 | 100.00"') > 0))
assert `_ok1'
mata: st_local("_ok2", strofreal(strpos(_lt, `"6.41 14.20 58.06 21.33 | 100.00"') > 0))
assert `_ok2'
mata: st_local("_ok3", strofreal(strpos(_lt, `"3.02 3.88 10.95 82.15 | 100.00"') > 0))
assert `_ok3'
assert `nt' == `npairs'

display as result "VALIDATION PASSED: 24_ch_27__claim1"
