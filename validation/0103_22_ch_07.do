* ----------------------------------------------------------------------------
* Validation script 0103: 22_ch_07
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 154 (Chapter 4)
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
* -- earlier block 22_ch_04 (22_ch04.tex:108)
local yr   2024
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data`yr'.csv" ///
     "$raw/chr`yr'.csv", replace
import delimited "$raw/chr`yr'.csv", clear varnames(1)
* -- earlier block 22_ch_06 (22_ch04.tex:137)
drop in 1                                  // the label row
rename prematuredeathrawvalue    yrslost
rename childreninpovertyrawvalue childpov
rename uninsuredrawvalue         uninsured
rename digitfipscode             fips
rename stateabbreviation         state
keep fips state name yrslost childpov uninsured
destring yrslost childpov uninsured, replace

* ==================== The block as printed =========================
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

* ==================== Checks on what the text says =================
assert _N == 254
assert cname[1] == "Brooks" & cname[2] == "Zavala" & cname[3] == "Duval" & cname[4] == "Red River" & cname[5] == "Cochran"
assert round(yrslost[1]) == 15149 & round(yrslost[2]) == 13737 & round(yrslost[3]) == 14316
assert round(yrslost[4]) == 17342 & round(yrslost[5]) == 13493
assert abs(childpov[1] - (47.1)) <= .05 & abs(childpov[2] - (41.9)) <= .05 & abs(childpov[3] - (38.7)) <= .05
assert abs(childpov[4] - (27.3)) <= .05 & abs(childpov[5] - (38.6)) <= .05
assert abs(uninsured[1] - (21.1)) <= .05 & abs(uninsured[2] - (20.4)) <= .05 & abs(uninsured[3] - (23.3)) <= .05
assert abs(uninsured[4] - (18.2)) <= .05 & abs(uninsured[5] - (28.6)) <= .05
* child poverty 27 to 47 percent; premature death 1.7 to 2.2 times the state rate (7,875)
forvalues i = 1/5 {
    assert inrange(childpov[`i'], 27, 47.5)
    assert inrange(yrslost[`i']/7875, 1.65, 2.25)
}
* gsort pushes missing scores to the bottom
count if missing(need)
local k = r(N)
assert !missing(need) in 1/`=_N-`k''
* the z-scores are standardized among counties with an observed value
summarize zd
assert abs(r(mean)) < 1e-6 & abs(r(sd) - 1) < 1e-6
* Red River's index comes mainly from premature mortality
assert zd[4] > zp[4]
* text: if either input is missing, the arithmetic mean in the code is missing too
assert missing(need) == (missing(yrslost) | missing(childpov))

display as result "VALIDATION PASSED: 22_ch_07"
