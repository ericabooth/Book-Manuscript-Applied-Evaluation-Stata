* ----------------------------------------------------------------------------
* Validation script 0260: 24_ch_27
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 687 (Chapter 6)
* Runs the block as printed, then checks the text's claims about it.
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

* ==================== The block as printed =========================
xtile wq = ln_wage, nq(4)      // quartile bin, 1-4
* within person, sorted by year: next recorded bin
bysort idcode (year): gen wq_next = wq[_n+1]
tab wq wq_next, row nofreq

* ==================== Checks on what the text says =================
quietly tab wq wq_next, matcell(_F)
local _n = r(N)
mata: _F = st_matrix("_F"); st_matrix("_R", 100*_F:/rowsum(_F))
assert abs(_R[1,1] - 61.19) < .005
assert abs(_R[1,2] - 26.49) < .005
assert abs(_R[1,3] - 8.7) < .005
assert abs(_R[1,4] - 3.62) < .005
assert abs(_R[2,1] - 20.44) < .005
assert abs(_R[2,2] - 49.51) < .005
assert abs(_R[2,3] - 25.01) < .005
assert abs(_R[2,4] - 5.03) < .005
assert abs(_R[3,1] - 6.41) < .005
assert abs(_R[3,2] - 14.2) < .005
assert abs(_R[3,3] - 58.06) < .005
assert abs(_R[3,4] - 21.33) < .005
assert abs(_R[4,1] - 3.02) < .005
assert abs(_R[4,2] - 3.88) < .005
assert abs(_R[4,3] - 10.95) < .005
assert abs(_R[4,4] - 82.15) < .005

display as result "VALIDATION PASSED: 24_ch_27"
