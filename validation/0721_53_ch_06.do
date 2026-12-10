* ----------------------------------------------------------------------------
* Validation script 0721: 53_ch_06
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 245 (Chapter 15)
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
* -- earlier block 53_ch_05 (53_ch15.tex:235)
local gh "https://raw.githubusercontent.com/ericabooth"
net install rateshrink, ///
    from("`gh'/rateshrink-stata-public/main/") replace force

* ==================== The block as printed =========================
clear
set seed 20260706
set obs 50
gen n = 5 + int(495*runiform()^2)
gen y = rbinomial(n, rbeta(8, 32))
rateshrink, success(y) denominator(n) ///
    generate(pshrunk) ci(95) rel(reliab)
display r(meanrel)

* ==================== Checks on what the text says =================
assert abs(r(meanrel) - 0.480) < 0.0005
assert abs(r(maxmove) - 0.206) < 0.0005
gen double raw = y/n
gen double move = abs(pshrunk - raw)
gsort -move
assert raw[1] == 0
assert abs(pshrunk[1] - 0.206) < 0.0005
summarize reliab if n == 208
assert abs(r(mean) - 0.65) < 0.005
summarize reliab if n == 9
assert abs(r(mean) - 0.07) < 0.005

display as result "VALIDATION PASSED: 53_ch_06"
