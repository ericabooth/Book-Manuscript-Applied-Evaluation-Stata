* ----------------------------------------------------------------------------
* Validation script 0135: 23_ch_07
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 134 (Chapter 5)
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

* -- earlier block 23_ch_04 (23_ch05.tex:75)
clear
set seed 20260704
set obs 48
egen site = seq(), block(6)      // 8 sites
bysort site: gen week = _n       // 6 weeks each
gen rate = 70 + rnormal(0, 6)    // target 70%
replace rate = rate - 14 if inlist(site,3,6) & week>=4
replace rate = min(max(rate,0),100)
* -- earlier block 23_ch_05 (23_ch05.tex:91)
summarize rate
local cl = 70
local sd = r(sd)
local lcl = `cl' - 2*`sd'
local ucl = `cl' + 2*`sd'
gen byte alarm = rate < `lcl'

* ==================== The block as printed =========================
twoway (line rate week, sort)                        ///
       (scatter rate week if alarm,                  ///
            mcolor(cranberry) msize(medium)),        ///
    by(site, note("") legend(off) rows(2))           ///
    yline(`cl', lp(dash)) yline(`lcl', lp(dot))      ///
    yline(`ucl', lp(dot)) ytitle("Response rate (%)") ///
    xtitle("Field week")

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
graph describe Graph
local gcmd `"`r(command)'"'
assert strpos(`"`gcmd'"', "by(site,") > 0
assert strpos(`"`gcmd'"', "if alarm") > 0 & strpos(`"`gcmd'"', "mcolor(cranberry)") > 0
assert strpos(`"`gcmd'"', "yline(`cl', lp(dash))") > 0
assert strpos(`"`gcmd'"', "yline(`lcl', lp(dot))") > 0 & strpos(`"`gcmd'"', "yline(`ucl', lp(dot))") > 0
assert `cl' == 70 & abs(`lcl' - 53.7) < 0.05
assert reldif(`cl' - `lcl', 2*`sd') < 1e-6 & reldif(`ucl' - `cl', 2*`sd') < 1e-6
quietly levelsof site
assert r(r) == 8 & 0`.Graph.n' == r(r) & 0`.Graph.rows' == 2
quietly levelsof site if alarm
assert "`r(levels)'" == "3 6"
quietly count if alarm
assert r(N) == 4
* prose claim (R2-E5, 2026-12-08): Text: "one panel per site, with the centerline and both limits overlaid as reference lines"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
graph describe Graph

display as result "VALIDATION PASSED: 23_ch_07"
