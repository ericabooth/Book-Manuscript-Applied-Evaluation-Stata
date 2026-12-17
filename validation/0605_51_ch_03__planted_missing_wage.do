* ----------------------------------------------------------------------------
* Validation script 0605: 51_ch_03__planted_missing_wage
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 137 (Chapter 13)
* Variant: fault plant (review, p. 279): with wages over 20 set to missing,
* the low-pay count is still 757, so only the missing-value assertion can stop
* the run; it must (r(9))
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
* The text says this block stops with r(9).
capture noisily {
* 120_clean.do
sysuse nlsw88, clear
replace wage = . if wage > 20
gen byte lowpay = wage < 5 if !missing(wage) // LLM's step
assert !missing(lowpay)         // no silent missings
assert inlist(lowpay, 0, 1)     // strictly binary
isid idcode                     // still one row per worker
count if lowpay
assert r(N) == 757      // expected count, per checklist
di as result "STEP 120 PASSED"
}
assert _rc == 9
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 51_ch_03__planted_missing_wage"
