* ----------------------------------------------------------------------------
* Validation script 0286: 31_ch_07
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 196 (Chapter 7)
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
* -- earlier block 31_ch_05 (31_ch07.tex:153)
* simulated: 50 sites, caseloads 5-500, rates ~ 0.20
clear
set seed 20260704
set obs 50
gen site  = _n
gen n     = 5 + int(495*runiform()^2)
gen ptrue = rbeta(8, 32)
gen y     = rbinomial(n, ptrue)
gen praw  = y/n
quietly summarize praw
scalar pbar = r(mean)
scalar s2   = r(Var)
gen sampv   = pbar*(1 - pbar)/n
quietly summarize sampv
scalar tau2 = max(s2 - r(mean), 1e-6)
scalar M    = pbar*(1 - pbar)/tau2 - 1
gen pshrunk = (y + M*pbar)/(n + M)
* -- earlier block 31_ch_06 (31_ch07.tex:177)
gen move    = pshrunk - praw
gen absmove = abs(move)
gsort -absmove
format praw pshrunk move %6.3f
list site n praw pshrunk move in 1/3, noobs

* ==================== The block as printed =========================
quietly summarize praw
local pmax = ceil(r(max)*20)/20
local pb   = pbar
twoway (function y = x, range(0 `pmax')                   ///
            lcolor(gs10) lpattern(dash))                  ///
       (scatter pshrunk praw [aweight=n],                 ///
            msymbol(Oh) mcolor(navy)),                    ///
    yline(`pb', lcolor(cranberry) lpattern(shortdash))

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* the graph in memory is the twoway the block drew: dashed y = x line to pmax, caseload-weighted scatter, grand-mean line
graph describe Graph
assert "`r(ft)'" == "live" & "`r(family)'" == "twoway"
assert strpos(`"`r(command)'"', "function y = x, range(0 `pmax')") > 0
assert strpos(`"`r(command)'"', "scatter pshrunk praw [aweight=n]") > 0
assert strpos(`"`r(command)'"', "yline(`pb',") > 0
assert abs(`pb' - 0.195) < 0.0005
* the 45-degree line spans every raw rate; all 50 sites have both rates and a caseload
quietly summarize praw
assert r(N) == 50 & r(min) >= 0 & `pmax' >= r(max) - 1e-9 & `pmax' < r(max) + 0.05 + 1e-9
quietly count if !missing(praw, pshrunk, n) & n > 0
assert r(N) == 50 & _N == 50
* every marker sits between its raw rate and the grand-mean line, and smaller caseloads moved farther
assert abs(pshrunk - `pb') <= abs(praw - `pb') + 1e-6
spearman n absmove
assert r(rho) < 0
* prose claim (R2-E5, 2026-12-08): Text: "plots all 50 sites, and the smallest markers moved farthest"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
graph describe Graph

display as result "VALIDATION PASSED: 31_ch_07"
