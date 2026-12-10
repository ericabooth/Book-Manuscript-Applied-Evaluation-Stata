* ----------------------------------------------------------------------------
* Validation script 0764: 60_ap_01__claim4
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 73 (Appendices)
* Claim: prose claim (audit 2026-12-05): text (Appendix A): "Stata 18 and
* later add the official hdidregress and xthdidregress commands"; "Stata 19's
* cate command". Validated 19.5; all three absent on 16.1 as expected.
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
if c(stata_version) < 19 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": Appendix A: the commands named are in Stata 18 and 19"
    exit
}

* ==================== The block as printed =========================
which hdidregress
which xthdidregress
which cate

display as result "VALIDATION PASSED: 60_ap_01__claim4"
