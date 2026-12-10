* ----------------------------------------------------------------------------
* Validation script 0673: 51_ch_30__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 923 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): text: TPR/FPR/precision definitions
* match faircheck r(table) columns 4-6 (verified in scratch)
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
* -- earlier block 51_ch_28 (51_ch13.tex:877)
clear
set seed 20260704
set obs 2000
gen byte groupB = runiform() < 0.5
gen risk = invlogit(rnormal(0,1) - 0.55*groupB)
gen byte select = risk > 0.5
label define grp 0 "Group A" 1 "Group B"
label values groupB grp
tabstat select, by(groupB) stat(mean n) nototal
quietly summarize select if groupB==0
local rA = r(mean)
quietly summarize select if groupB==1
local rB = r(mean)
local ratio = min(`rA',`rB')/max(`rA',`rB')
di "4/5 ratio = " %5.3f `ratio' ///
    cond(`ratio' < 0.80, "  <-- ADVERSE IMPACT", "  ok")

* -- setup for this block
gen byte need = runiform() < risk

* ==================== The block as printed =========================
faircheck need select, by(groupB)

* ==================== Checks on what the text says =================
matrix T = r(table)
forvalues g = 0/1 {
    quietly summarize select if !need & groupB == `g'
    assert abs(r(mean) - T[`g'+1, 5]) < 1e-9
    quietly summarize need if select & groupB == `g'
    assert abs(r(mean) - T[`g'+1, 6]) < 1e-9
    quietly summarize select if need & groupB == `g'
    assert abs(r(mean) - T[`g'+1, 4]) < 1e-9
}

display as result "VALIDATION PASSED: 51_ch_30__claim1"
