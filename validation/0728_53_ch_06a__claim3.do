* ----------------------------------------------------------------------------
* Validation script 0728: 53_ch_06a__claim3
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 265 (Chapter 15)
* Claim: text: the 0.1.2 test for a zero denominator could not fail: its data
* held success counts above their denominators (row 4 itself and row 2 left
* over), so with fault 5 planted the next check still stopped the command with
* r(459); the test for a negative count had the same weakness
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
local gh "https://raw.githubusercontent.com/ericabooth"
copy "`gh'/rateshrink-stata-public/454016d47a580a1eb16db3460f14e09c8abac609/rateshrink.ado" rs012.ado, replace
mkdir f5
mkdir fneg
filefilter rs012.ado f5/rateshrink.ado, from("\LQdenominator\RQ > 0 if") to("\LQdenominator\RQ >= 0 if") replace
assert r(occurrences) == 1
filefilter rs012.ado fneg/rateshrink.ado, from("\LQsuccess\RQ >= 0 if") to("\LQsuccess\RQ >= -100 if") replace
assert r(occurrences) == 1
adopath ++ "`c(pwd)'/f5"
discard
clear
set obs 10
gen n = 10
gen y = 5
replace y = 12 in 2
replace n = 0 in 4
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc == 459
replace y = 5 in 2
replace y = 0 in 4
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc != 459
capture drop zz
adopath - "`c(pwd)'/f5"
adopath ++ "`c(pwd)'/fneg"
discard
replace n = 10 in 4
replace y = 5 in 4
replace y = 12 in 2
replace y = -2 in 3
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc == 459
replace y = 5 in 2
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc != 459
capture drop zz
adopath - "`c(pwd)'/fneg"
discard

display as result "VALIDATION PASSED: 53_ch_06a__claim3"
