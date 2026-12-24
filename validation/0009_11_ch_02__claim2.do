* ----------------------------------------------------------------------------
* Validation script 0009: 11_ch_02__claim2
* Book: LaTeXBookCode/src/chapters/11_ch01.tex, line 107 (Chapter 1)
* Claim: prose claim (audit 2026-12-05): Caption: "Two sites clear their
* target and three fall short, with the largest shortfalls at Cedar and Fork"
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
global figures "$VALDIR/figures"
capture mkdir "$figures"
* -- earlier block 11_ch_02 (11_ch01.tex:107)
clear
set seed 20260704
set obs 5
gen site = ""
replace site = "Bluff"    in 1
replace site = "Cedar"    in 2
replace site = "Delta"    in 3
replace site = "Elm"      in 4
replace site = "Fork"     in 5

* Each site committed to a target rural share matched to its catchment (sites
* in more rural regions committed to more). Observed share is the target
* plus site-level noise; with this seed two sites clear the bar and three fall
* short (Fork by 10 points, Cedar by 3, Bluff by 1).
gen target = .
replace target = 35 in 1
replace target = 45 in 2
replace target = 40 in 3
replace target = 55 in 4
replace target = 50 in 5
gen noise = rnormal(0, 12)
summarize noise, meanonly
replace noise = noise - r(mean)   // center so gaps straddle zero
gen observed = round(target + noise)
replace observed = 0   if observed < 0
replace observed = 100 if observed > 100
drop noise
graph bar (asis) target observed, ///
    over(site, label(labsize(small))) ///
    bar(1, color(gs10)) bar(2, color(navy)) ///
    blabel(bar, format(%3.0f)) ///
    ytitle("Percent of enrollees who are rural") ///
    yscale(range(0 70)) ///
    legend(order(1 "Target" 2 "Observed")) ///
    title("Rural enrollment share by site (simulated)", ///
        size(medium)) ///
    note("Simulated data, seed 20260704.", ///
        size(small)) ///
    graphregion(margin(l=2 r=6)) ysize(4) xsize(7.2)
graph export "$figures/ch01_reach.png", ///
    replace width(2400)

* ==================== The block as printed =========================
list site target observed, clean noobs

* ==================== Checks on what the text says =================
gen gap = observed - target
count if gap > 0
assert r(N) == 2
count if gap < 0
assert r(N) == 3
assert gap == -10 if site == "Fork"
assert gap == -3 if site == "Cedar"
assert gap == -1 if site == "Bluff"
drop gap

display as result "VALIDATION PASSED: 11_ch_02__claim2"
