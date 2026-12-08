* ----------------------------------------------------------------------------
* Validation script 0133: 23_ch_05__claim5
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 91 (Chapter 5)
* Claim: Exercise 4: with a site-week missing, the chart and the alert list
* still draw without complaint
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

* -- earlier block 23_ch_04 (23_ch05.tex:75)
clear
set seed 20260704
set obs 48
egen site = seq(), block(6)      // 8 sites
bysort site: gen week = _n       // 6 weeks each
gen rate = 70 + rnormal(0, 6)    // target 70%
replace rate = rate - 14 if inlist(site,3,6) & week>=4
replace rate = min(max(rate,0),100)

* ==================== The block as printed =========================
drop if site == 3 & week == 5
summarize rate
local cl = 70
local sd = r(sd)
local lcl = `cl' - 2*`sd'
local ucl = `cl' + 2*`sd'
gen byte alarm = rate < `lcl'
display "LCL = " %4.1f `lcl'
format rate %5.2f
list site week rate if alarm, clean noobs
twoway (line rate week, sort)                        ///
       (scatter rate week if alarm,                  ///
            mcolor(cranberry) msize(medium)),        ///
    by(site, note("") legend(off) rows(2))           ///
    yline(`cl', lp(dash)) yline(`lcl', lp(dot))      ///
    yline(`ucl', lp(dot)) ytitle("Response rate (%)") ///
    xtitle("Field week")

display as result "VALIDATION PASSED: 23_ch_05__claim5"
