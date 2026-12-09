* ----------------------------------------------------------------------------
* Validation script 0613: 60_ap_01__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 70 (Appendices)
* Claim: Appendix B margin: estat bdecomp after xtdidregress reports the Bacon
* decomposition (19.5)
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
if c(stata_version) < 18 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": Appendix B margin: estat bdecomp after xtdidregress is in Stata 18 and later"
    exit
}

* ==================== The block as printed =========================
clear
set seed 1
set obs 30
gen id = _n
gen adopt = cond(id <= 10, 4, cond(id <= 20, 7, .))
expand 10
bysort id: gen t = _n
gen treat = !missing(adopt) & t >= adopt
gen y = rnormal() + 2*treat + 0.1*t
xtset id t
xtdidregress (y) (treat), group(id) time(t)
estat bdecomp

* ==================== Checks on what the text says =================
assert r(N_cohorts) == 3
matrix cb = r(atet_comp_b)
matrix cw = r(atet_comp_w)
assert abs(cw[1,1] + cw[1,2] + cw[1,3] - 1) < 1e-6
assert abs(cb[1,1]*cw[1,1] + cb[1,2]*cw[1,2] + cb[1,3]*cw[1,3] - r(atet)) < 1e-6

display as result "VALIDATION PASSED: 60_ap_01__claim2"
