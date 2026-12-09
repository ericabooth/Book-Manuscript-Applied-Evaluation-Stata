* ----------------------------------------------------------------------------
* Validation script 0513: 51_ch_20
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 568 (Chapter 13)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* -- setup for this block
clear
*--- (d) Optional figure: per-category agreement of model vs gold standard --*
* Rebuild the gold-standard frame to chart where the model agrees least.
clear
set seed 20260704
set obs 150
gen truth = 1 + int(5 * runiform())
gen byte hit = runiform() < 0.85
gen model = truth
replace model = 1 + mod(truth + int(4*runiform()), 5) if !hit
label define bar 1 "transport" 2 "childcare" 3 "schedule" ///
    4 "none" 5 "other"
label values truth bar
gen byte agree = truth==model

* ==================== The block as printed =========================
graph bar (mean) agree, ///
    over(truth, label(labsize(small))) ///
    ytitle("Share LLM matches gold standard") ///
    title("LLM-human agreement by barrier category", ///
        size(medium)) ///
    note("Simulated 150-note gold standard, seed 20260704", ///
        size(vsmall)) ///
    bar(1, color(navy)) blabel(bar, format(%4.2f)) ///
    graphregion(margin(l=2 r=6))

* ==================== Checks on what the text says =================
frame copy default chk, replace
frame chk {
    collapse (mean) agree (count) n = agree, by(truth)
    list
    assert abs(agree - .81) < .005 if truth == 4
    assert agree > agree[4] if truth != 4
    assert agree >= .825 & agree < .945 if truth != 4
    summarize n
    assert r(min) == 26 & r(max) == 36
}
frame drop chk

display as result "VALIDATION PASSED: 51_ch_20"
