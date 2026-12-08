* ----------------------------------------------------------------------------
* Validation script 0521: 51_ch_28__ex4_off025
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 722 (Chapter 13)
* Variant: Exercise 4: at offset 0.25 the ratio is still below 0.80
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

* ==================== The block as printed =========================
clear
set seed 20260704
set obs 2000
gen byte groupB = runiform() < 0.5
gen risk = invlogit(rnormal(0,1) - 0.25*groupB)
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

* ==================== Checks on what the text says =================
quietly summarize select if groupB==0
local a = r(mean)
quietly summarize select if groupB==1
local b = r(mean)
local r = min(`a',`b')/max(`a',`b')
display "EX4 ratio " %5.3f `r'
assert `r' < 0.80

display as result "VALIDATION PASSED: 51_ch_28__ex4_off025"
