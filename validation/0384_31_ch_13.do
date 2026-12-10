* ----------------------------------------------------------------------------
* Validation script 0384: 31_ch_13
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 370 (Chapter 7)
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

* ==================== The block as printed =========================
sysuse nlsw88, clear
set seed 20260706
quietly regress wage grade tenure
generate byte train = runiform() < 0.5 if e(sample)
* fit on the training half, score the calibration half
regress wage grade tenure if train == 1
predict double yhat
generate double absres = abs(wage - yhat) if train == 0
* the half-width is the k-th smallest calibration residual
count if !missing(absres)
local k = ceil(0.9 * (r(N) + 1))
sort absres
display "Q = " %5.2f absres[`k']

* ==================== Checks on what the text says =================
assert `k' == 978
assert abs(absres[`k'] - 5.77) < .005
count if train == 1
assert r(N) == 1144
count if train == 0
assert r(N) == 1085

display as result "VALIDATION PASSED: 31_ch_13"
