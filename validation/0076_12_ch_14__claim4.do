* ----------------------------------------------------------------------------
* Validation script 0076: 12_ch_14__claim4
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 448 (Chapter 2)
* Claim: text: since Stata 19, areg and xtreg, fe absorb several categorical
* variables and match the regression with explicit indicators; Stata 16.1
* refuses both calls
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
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
sysuse nlsw88, clear
capture noisily areg wage hours ttl_exp, absorb(industry occupation)
local rc1 = _rc
if !`rc1' local b1 = _b[hours]
xtset industry
capture noisily xtreg wage hours ttl_exp, fe absorb(occupation)
local rc2 = _rc
if !`rc2' local b2 = _b[hours]
regress wage hours ttl_exp i.industry i.occupation
local b0 = _b[hours]

* ==================== Checks on what the text says =================
if c(stata_version) < 19 {
    assert `rc1' != 0 & `rc2' != 0
}
else {
    assert `rc1' == 0 & `rc2' == 0
    assert reldif(`b1', `b0') < 1e-6 & reldif(`b2', `b0') < 1e-6
}

display as result "VALIDATION PASSED: 12_ch_14__claim4"
