* ----------------------------------------------------------------------------
* Validation script 0724: 53_ch_06__claim2
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 250 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L254): "rateshrink falls back
* to a uniform prior and reports the fallback." Log shows '... back to a
* uniform prior (alpha=1, beta=1)'. Validated 19.5.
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
* -- earlier block 53_ch_05 (53_ch15.tex:240)
local gh "https://raw.githubusercontent.com/ericabooth"
net install rateshrink, ///
    from("`gh'/rateshrink-stata-public/main/") replace force

* ==================== The block as printed =========================
clear
set obs 40
gen n = 200
gen y = cond(_n <= 20, 0, 200)
rateshrink, success(y) denominator(n) generate(pf)

* ==================== Checks on what the text says =================
assert r(alpha) == 1 & r(beta) == 1

display as result "VALIDATION PASSED: 53_ch_06__claim2"
