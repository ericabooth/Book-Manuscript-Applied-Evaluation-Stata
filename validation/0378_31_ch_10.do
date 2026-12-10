* ----------------------------------------------------------------------------
* Validation script 0378: 31_ch_10
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 267 (Chapter 7)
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
power twomeans 50 (52 53 54), sd(10) n(300) ///
    table(N delta power)

* ==================== Checks on what the text says =================
matrix _T = r(pss_table)
assert abs(_T[1,3] - .4078) < .00005 & abs(_T[2,3] - .7356) < .00005 & abs(_T[3,3] - .9323) < .00005
* Type M: only estimates above about 2.3 points reach significance at N = 300
assert abs(invttail(298, .025)*sqrt(2*10^2/150) - 2.3) < .05

display as result "VALIDATION PASSED: 31_ch_10"
