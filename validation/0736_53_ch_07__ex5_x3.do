* ----------------------------------------------------------------------------
* Validation script 0736: 53_ch_07__ex5_x3
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 314 (Chapter 15)
* Variant: Exercise 5: with x^3 in the loop body, the bench file's assert
* comparing the columns stops the run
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
        quietly replace y3 = x^3 in `i' // loop
    }
timer off 3
timer list

* ==================== Checks on what the text says =================
mata: L = strtrim(cat("$BOOKROOT/code/ch15_bench.do"))
mata: st_numscalar("has", any(L :== "assert reldif(y1, y2) < 1e-12") & any(L :== "assert reldif(y1, y3) < 1e-12"))
assert scalar(has) == 1
assert reldif(y1, y2) < 1e-12
capture noisily assert reldif(y1, y3) < 1e-12
assert _rc == 9

display as result "VALIDATION PASSED: 53_ch_07__ex5_x3"
