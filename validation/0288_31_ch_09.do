* ----------------------------------------------------------------------------
* Validation script 0288: 31_ch_09
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 234 (Chapter 7)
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

* Packages this block uses, installed into the empty folder above
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
* simulated: 50 sites
clear
set seed 20260706
set obs 50
gen n = 5 + int(495*runiform()^2)
gen y = rbinomial(n, rbeta(8, 32))
rateshrink, success(y) denominator(n) ///
    generate(pshrunk) ci(95) rel(reliab)

* ==================== Checks on what the text says =================
local a = r(alpha)
local b = r(beta)
local mr = r(meanrel)
assert abs(`a' - 24.4) < .05 & abs(`b' - 89.1) < .05
assert abs(`a' + `b' - 113.5) < .05
assert abs(`mr' - 0.48) < .005
assert abs(reliab - n/(n + `a' + `b')) < 1e-6
summarize reliab, meanonly
assert abs(r(mean) - 0.48) < .005
gen double _mv = abs(pshrunk - y/n)
gsort -_mv
assert y[1] == 0 & abs(pshrunk[1] - .206) < .0005
assert abs(reliab[1] - n[1]/(n[1] + `a' + `b')) < 1e-6
drop _mv

display as result "VALIDATION PASSED: 31_ch_09"
