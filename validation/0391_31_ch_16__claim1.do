* ----------------------------------------------------------------------------
* Validation script 0391: 31_ch_16__claim1
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 491 (Chapter 7)
* Claim: Exercise 8: a hand-picked gold subset leaves the bias; the interval
* no longer covers 0.30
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

* -- setup for this block
clear
set seed 20260704
set obs 5000
gen byte transport = runiform() < 0.30
gen byte ml = cond(transport, runiform() < 0.70, runiform() >= 0.95)
* convenience gold: the first 150 notes on which the machine agrees with the truth
gen byte gold = (ml == transport)
replace gold = 0 if sum(gold) > 150

* ==================== The block as printed =========================
quietly summarize ml                   // all machine labels
local p_ml_all = r(mean)
local N = r(N)
local v_ml = r(Var)
gen diff = transport - ml if gold      // human minus machine
quietly summarize diff
local p_corr = `p_ml_all' + r(mean)
local v_gap = r(Var)/r(N)
quietly correlate ml diff if gold, covariance
local cov_md = r(cov_12)
local se_corr = sqrt(`v_ml'/`N' + `v_gap' ///
                     + 2*`cov_md'/`N')
display %5.3f `p_ml_all' "  " %5.3f `p_corr' "  [" ///
    %5.3f `p_corr'-1.96*`se_corr' ", " ///
    %5.3f `p_corr'+1.96*`se_corr' "]"

* ==================== Checks on what the text says =================
count if gold
assert r(N) == 150
assert !((`p_corr' - 1.96*`se_corr') < 0.30 & 0.30 < (`p_corr' + 1.96*`se_corr'))

display as result "VALIDATION PASSED: 31_ch_16__claim1"
