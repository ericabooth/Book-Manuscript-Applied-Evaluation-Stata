* ----------------------------------------------------------------------------
* Validation script 0650: 51_ch_17__claim4
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 525 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): text as corrected: percentile
* interval 0.75 to 0.89 (verified in scratch)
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
* -- earlier block 51_ch_17 (51_ch13.tex:525)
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
bootstrap r(kappa), reps(2000): kap truth model
estat bootstrap, percentile

* ==================== Checks on what the text says =================
matrix P = e(ci_percentile)
assert abs(P[1,1] - .7480) < .0005 & abs(P[2,1] - .8907) < .0005
assert round(P[1,1], .01) == .75

display as result "VALIDATION PASSED: 51_ch_17__claim4"
