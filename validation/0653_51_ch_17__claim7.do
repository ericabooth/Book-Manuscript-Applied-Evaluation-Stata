* ----------------------------------------------------------------------------
* Validation script 0653: 51_ch_17__claim7
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 527 (Chapter 13)
* Claim: margin note: set seed before the prefix gives the same bootstrap as
* seed(); rseed() works from StataNow 19.5 and is rejected (r(198)) before it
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}
* -- earlier block 51_ch_17 (51_ch13.tex:527)
clear
set seed 20260704
set obs 150
gen truth = 1 + int(5 * runiform())          // 1..5 barrier categories
gen byte hit = runiform() < 0.85              // model agrees 85% of the time
gen model = truth
replace model = 1 + mod(truth + int(4*runiform()), 5) if !hit
label define bar 1 "transport" 2 "childcare" 3 "schedule" ///
    4 "none" 5 "other"
label values truth model bar
* truth = human gold standard; model = ~85% agreement
kap truth model

* ==================== The block as printed =========================
set seed 20260704
bootstrap r(kappa), reps(200): kap truth model
matrix A = e(V)
bootstrap r(kappa), reps(200) seed(20260704): kap truth model
matrix B = e(V)
if c(stata_version) >= 19.5 {
    bootstrap r(kappa), reps(200) rseed(20260704): kap truth model
    matrix C = e(V)
    assert mreldif(A, C) == 0
}
else {
    capture bootstrap r(kappa), reps(200) rseed(20260704): kap truth model
    assert _rc == 198
}

* ==================== Checks on what the text says =================
assert mreldif(A, B) == 0

display as result "VALIDATION PASSED: 51_ch_17__claim7"
