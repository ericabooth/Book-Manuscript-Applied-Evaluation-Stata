* ----------------------------------------------------------------------------
* Validation script 0722: 53_ch_06__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 245 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L221, L251): pbar "is the mean
* of the unit rates", w_i "is the reliability column" in the shrinkage
* formula; the zero "rests on only a handful of observations" and shrinks
* "toward a mean rate of about 0.21". Validated 19.5.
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
* -- earlier block 53_ch_06 (53_ch15.tex:245)
clear
set seed 20260706
set obs 50
gen n = 5 + int(495*runiform()^2)
gen y = rbinomial(n, rbeta(8, 32))
rateshrink, success(y) denominator(n) ///
    generate(pshrunk) ci(95) rel(reliab)
display r(meanrel)

* ==================== The block as printed =========================
local m = r(mean)
gen double raw = y/n
summarize raw, meanonly
local pbar = r(mean)
gen double chk = reliab*raw + (1 - reliab)*`m'
summarize n if raw == 0, meanonly
local n0 = r(max)

* ==================== Checks on what the text says =================
assert abs(`m' - `pbar') < 1e-9
assert abs(`m' - 0.21) < 0.005
assert reldif(chk, pshrunk) < 1e-9
assert `n0' <= 9

display as result "VALIDATION PASSED: 53_ch_06__claim1"
