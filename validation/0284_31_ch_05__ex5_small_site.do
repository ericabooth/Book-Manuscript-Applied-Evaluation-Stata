* ----------------------------------------------------------------------------
* Validation script 0284: 31_ch_05__ex5_small_site
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 153 (Chapter 7)
* Variant: Exercise 5: a five-person site with three successes, raw 0.60, is
* pulled toward the grand mean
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
* simulated: 50 sites, caseloads 5-500, rates ~ 0.20
clear
set seed 20260704
set obs 50
gen site  = _n
gen n     = 5 + int(495*runiform()^2)
gen ptrue = rbeta(8, 32)
gen y     = rbinomial(n, ptrue)
set obs 51
replace site = 51 in 51
replace n = 5 in 51
replace y = 3 in 51
gen praw  = y/n
quietly summarize praw
scalar pbar = r(mean)
scalar s2   = r(Var)
gen sampv   = pbar*(1 - pbar)/n
quietly summarize sampv
scalar tau2 = max(s2 - r(mean), 1e-6)
scalar M    = pbar*(1 - pbar)/tau2 - 1
gen pshrunk = (y + M*pbar)/(n + M)

* ==================== Checks on what the text says =================
assert site[51] == 51 & abs(praw[51] - .60) < 1e-6
* pulled most of the way from 0.60 toward the grand mean
assert abs(pshrunk[51] - pbar) < abs(pshrunk[51] - praw[51])
assert abs(pbar - .195) < .01

display as result "VALIDATION PASSED: 31_ch_05__ex5_small_site"
