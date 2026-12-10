* ----------------------------------------------------------------------------
* Validation script 0321: 24_ch_24
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 567 (Chapter 6)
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
* -- earlier block 24_ch_22 (24_ch06.tex:539)
webuse nlswork, clear
xtset idcode year
xtdescribe, patterns(0)

* ==================== The block as printed =========================
bysort idcode (year): gen first  = (_n == 1)
bysort idcode (year): gen leaver = (year[_N] < 88)
ttest ln_wage if first & year == 68, by(leaver)
ttest grade   if first & year == 68, by(leaver)

* ==================== Checks on what the text says =================
quietly ttest ln_wage if first & year == 68, by(leaver)
assert r(N_1) + r(N_2) == 1375 & r(N_2) == 805
assert abs(r(mu_1) - 1.45) < .005 & abs(r(mu_2) - 1.43) < .005
assert abs(abs(r(mu_1) - r(mu_2)) - 0.02) < .005
assert abs(abs(r(t)) - 0.9) < .05
quietly ttest grade if first & year == 68, by(leaver)
assert abs(r(mu_1) - 11.9) < .05 & abs(r(mu_2) - 11.7) < .05
assert abs(abs(r(t)) - 2.6) < .05
* the three-or-fewer-rows definition
bysort idcode: gen T_i = _N
gen short = (T_i <= 3)
quietly ttest ln_wage if first, by(short)
assert abs((r(mu_2) - r(mu_1)) - 0.07) < .01
count if first & short
assert r(N) == 1529
count if first & short & !leaver
assert r(N) == 407
count if first & short & year >= 80
assert r(N) == 553
drop T_i short

display as result "VALIDATION PASSED: 24_ch_24"
