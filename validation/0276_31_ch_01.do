* ----------------------------------------------------------------------------
* Validation script 0276: 31_ch_01
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 41 (Chapter 7)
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
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
* simulated: 400 caregivers, one weak item (item6)
set seed 20260704
set obs 400
gen latent = rnormal()
forvalues j = 1/5 {
    gen item`j' = round(3 + latent + rnormal(0, 1))
    replace item`j' = 1 if item`j' < 1
    replace item`j' = 5 if item`j' > 5
}
gen item6 = round(3 + 0.15*latent + rnormal(0, 1))
replace item6 = 1 if item6 < 1
replace item6 = 5 if item6 > 5
alpha item1-item6, item

* ==================== Checks on what the text says =================
assert abs(r(alpha) - .7576) < .00005

display as result "VALIDATION PASSED: 31_ch_01"
