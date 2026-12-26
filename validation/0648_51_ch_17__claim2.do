* ----------------------------------------------------------------------------
* Validation script 0648: 51_ch_17__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 525 (Chapter 13)
* Claim: text: with the rngstate restore after the bootstrap, part (e) gives
* the table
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

* -- setup for this block
local rngstate = c(rngstate)
set seed 20260704
bootstrap r(kappa), reps(2000): kap truth model
estat bootstrap, percentile
matrix P = e(ci_percentile)       // the chapter: 0.75 to 0.89
assert abs(P[1,1] - .748) < .0005 & abs(P[2,1] - .8907) < .0005
set rngstate `rngstate'
gen mA = model
foreach m in B C {
    local p = cond("`m'"=="B", 0.80, 0.78)
    gen byte hit`m' = runiform() < `p'
    gen m`m' = truth
    replace m`m' = 1 + mod(truth + int(4*runiform()), 5) if !hit`m'
    label values m`m' bar
}
* how many of the three models back the modal (most common) label:
* count how many models share each model's label, take the row max.
gen byte cA = (mA==mA) + (mB==mA) + (mC==mA)
gen byte cB = (mA==mB) + (mB==mB) + (mC==mB)
gen byte cC = (mA==mC) + (mB==mC) + (mC==mC)
egen byte n_agree = rowmax(cA cB cC)
label define agr 3 "3/3 unanimous" 2 "2/3 majority" 1 "1/3 split"
label values n_agree agr

* ==================== The block as printed =========================
tab n_agree

* ==================== Checks on what the text says =================
count if n_agree == 3
assert r(N) == 80
count if n_agree == 2
assert r(N) == 58
count if n_agree == 1
assert r(N) == 12

display as result "VALIDATION PASSED: 51_ch_17__claim2"
