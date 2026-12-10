* ----------------------------------------------------------------------------
* Validation script 0153: 22_ch_08
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 210 (Chapter 4)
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
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"
* -- earlier block 22_ch_04 (22_ch04.tex:111)
local yr   2024
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data`yr'.csv" ///
     "$raw/chr`yr'.csv", replace
import delimited "$raw/chr`yr'.csv", clear varnames(1)
* -- earlier block 22_ch_06 (22_ch04.tex:140)
drop in 1                                  // the label row
rename prematuredeathrawvalue    yrslost
rename childreninpovertyrawvalue childpov
rename uninsuredrawvalue         uninsured
rename digitfipscode             fips
rename stateabbreviation         state
keep fips state name yrslost childpov uninsured
destring yrslost childpov uninsured, replace
* -- earlier block 22_ch_07 (22_ch04.tex:157)
keep if state=="TX" & name!="Texas"        // 254 counties
replace childpov  = 100*childpov           // proportions to percent
replace uninsured = 100*uninsured
gen cname = subinstr(name, " County", "", 1)
egen zd = std(yrslost)
egen zp = std(childpov)
gen need = (zd + zp)/2
gsort -need
format yrslost %8.0fc
format childpov uninsured %4.1f
list cname yrslost childpov uninsured in 1/5, ///
    clean noobs

* ==================== The block as printed =========================
gen mlab = cname if _n <= 5   // five highest-need
scatter yrslost childpov, msymbol(Oh)      ///
    mcolor(navy%60) mlabel(mlab)           ///
    xline(19.2, lpattern(dash))            ///
    yline(7875, lpattern(dash))            ///
    xtitle("Children in poverty (%)")      ///
    ytitle("Years of life lost, per 100k")
graph export "$figures/ch04_chr_scatter.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch04_chr_scatter.png"
count if mlab != ""
assert r(N) == 5
* the five labeled counties sit in the upper-right quadrant of the reference lines
assert childpov > 19.2 & yrslost > 7875 if mlab != ""

display as result "VALIDATION PASSED: 22_ch_08"
