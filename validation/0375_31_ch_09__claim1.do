* ----------------------------------------------------------------------------
* Validation script 0375: 31_ch_09__claim1
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 233 (Chapter 7)
* Claim: margin: 'If the sites vary too much to identify a prior at all, the
* command says so and falls back to a uniform prior' (half the sites at 0
* percent, half at 100)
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

* -- setup for this block
clear
set obs 10
gen n = 50
gen y = cond(mod(_n, 2), 0, 50)
capture log close rsflat
log using "rsflat.log", text replace name(rsflat)

* ==================== The block as printed =========================
rateshrink, success(y) denominator(n) generate(pshrunk)

* ==================== Checks on what the text says =================
local a = r(alpha)
local b = r(beta)
capture log close rsflat
mata: _ll = cat("rsflat.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"falling back to a uniform prior"') > 0))
assert `_ok0'
assert `a' == 1 & `b' == 1

display as result "VALIDATION PASSED: 31_ch_09__claim1"
