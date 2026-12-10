* ----------------------------------------------------------------------------
* Validation script 0718: 53_ch_04__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 143 (Chapter 15)
* Claim: margin (53_ch15.tex:192): version 0.1.1 ran ci(0) as no interval;
* 0.1.2 rejects it and its changelog says why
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

* ==================== The block as printed =========================
capture mkdir v011
copy "https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/2e0efa0fcc1cc2530f5c9762d08ea46d638ddb31/rateshrink.ado" "v011/rateshrink.ado", replace
mata: st_numscalar("is011", strpos(cat("v011/rateshrink.ado")[1], "*! version 0.1.1 ") == 1)
assert scalar(is011) == 1
clear
set obs 10
gen n = 20
gen y = _n
* version 0.1.1: ci(0) runs and silently writes no interval
adopath ++ "`c(pwd)'/v011"
discard
capture noisily rateshrink, success(y) denominator(n) generate(p0) ci(0)
local rc011 = _rc
capture confirm variable p0_lb
local lb011 = _rc
capture drop p0
adopath - "`c(pwd)'/v011"
discard
* the installed release rejects it
capture noisily rateshrink, success(y) denominator(n) generate(p0) ci(0)
local rcnow = _rc

* ==================== Checks on what the text says =================
assert `rc011' == 0 & `lb011' == 111
assert `rcnow' != 0
capture confirm variable p0
assert _rc == 111
* the changelog line for 0.1.2 names the change
findfile rateshrink.ado
mata: st_numscalar("cl", any(regexm(cat(st_global("r(fn)")), "^[*] 0[.]1[.]2 .*ci[(]0[)]")))
assert scalar(cl) == 1

display as result "VALIDATION PASSED: 53_ch_04__claim1"
