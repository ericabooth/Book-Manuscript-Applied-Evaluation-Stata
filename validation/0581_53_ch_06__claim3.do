* ----------------------------------------------------------------------------
* Validation script 0581: 53_ch_06__claim3
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 243 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L254): "Asking for rel() under
* the Poisson-gamma model exits with an error rather than returning a
* misleading number." Validated 19.5.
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
* -- earlier block 53_ch_05 (53_ch15.tex:233)
local gh "https://raw.githubusercontent.com/ericabooth"
net install rateshrink, ///
    from("`gh'/rateshrink-stata-public/main/") replace force
* -- earlier block 53_ch_06 (53_ch15.tex:243)
clear
set seed 20260706
set obs 50
gen n = 5 + int(495*runiform()^2)
gen y = rbinomial(n, rbeta(8, 32))
rateshrink, success(y) denominator(n) ///
    generate(pshrunk) ci(95) rel(reliab)
display r(meanrel)

* ==================== The block as printed =========================
* The text says this block stops with r(198).
capture noisily {
rateshrink, success(y) denominator(n) generate(pg) type(ebgamma) rel(rg)
}
assert _rc == 198
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
capture confirm variable pg
assert _rc == 111
capture confirm variable rg
assert _rc == 111

display as result "VALIDATION PASSED: 53_ch_06__claim3"
