* ----------------------------------------------------------------------------
* Validation script 0799: 60_ap_09a__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 337 (Appendices)
* Claim: text: version A agrees on 96.5 percent on average; 16 of 20 occurs
* fewer than 1 time in 100 and stops; 17 of 20 stops; 19 of 20 passes; the
* cache warning cannot fire with 20 records; interval 58 to 92 percent; bounds
* 14, 6, and 3 percent for 20, 50, and 100 records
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
local p0 = (95+100+100+100+85+100+95+95+100+95)/1000
assert abs(`p0' - 0.965) < 1e-12
assert abs((1 - binomialtail(20, 17, `p0')) - 0.0046) < 0.00005
assert abs((1 - binomialtail(20, 18, `p0')) - 0.031) < 0.0005
assert abs((1 - binomialtail(20, 20, `p0')) - 0.51) < 0.005
assert abs(binomialtail(20, 20, `p0') - 0.49) < 0.005
assert abs(100*(1 - 0.05^(1/20)) - 13.9) < 0.05
assert abs(100*(1 - 0.05^(1/100)) - 3.0) < 0.05
assert round(100*(1 - 0.05^(1/20))) == 14 & round(100*(1 - 0.05^(1/50))) == 6
assert (1 - binomialtail(20, 17, `p0')) < 0.01 & (1 - binomialtail(20, 18, `p0')) < 0.05
assert (1 - binomialtail(20, 20, `p0')) > 0.05 & binomialtail(20, 20, `p0') > 0.05
cii proportions 20 16, wilson
assert round(100*r(lb)) == 58 & round(100*r(ub)) == 92

display as result "VALIDATION PASSED: 60_ap_09a__claim2"
