* ----------------------------------------------------------------------------
* Validation script 0586: 53_ch_07__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 305 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): Exercise 5: "Change the loop body in
* ch15_bench.do so it computes x^3 instead of x^2, rerun the do-file, and
* confirm that the assert ... stops the run" (path may be written as
* {CODE}/ch15_bench.do). Validated 19.5: 999,998 contradictions, r(9).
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
* The text says this block stops with r(9).
capture noisily {
filefilter "$BOOKROOT/code/ch15_bench.do" bench_x3.do, from("y3 = x^2") to("y3 = x^3") replace
assert r(occurrences) == 1
do bench_x3.do
}
assert _rc == 9
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 53_ch_07__claim1"
