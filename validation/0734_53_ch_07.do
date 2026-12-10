* ----------------------------------------------------------------------------
* Validation script 0734: 53_ch_07
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 308 (Chapter 15)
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

* ==================== The block as printed =========================
capture set processors 1     // one core, as in Stata/SE
set seed 20260704
set obs 1000000
gen double x = runiform()
timer clear
timer on 1
    gen double y1 = x^2                 // vectorized
timer off 1
gen double y2 = .
timer on 2
    mata: st_store(., "y2", st_data(., "x"):^2)
timer off 2
gen double y3 = .
timer on 3
    forvalues i = 1/`=_N' {
        quietly replace y3 = x^2 in `i' // loop
    }
timer off 3
timer list

* ==================== Checks on what the text says =================
quietly timer list
assert r(t2) < 0.05
assert y1 == y2 & y2 == y3
timer list
assert r(t1) < 0.05
assert r(t3) > 20*r(t1)

display as result "VALIDATION PASSED: 53_ch_07"
