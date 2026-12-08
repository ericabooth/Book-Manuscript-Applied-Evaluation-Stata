* ----------------------------------------------------------------------------
* Validation script 0096: 22_ch_04
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 108 (Chapter 4)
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

* ==================== The block as printed =========================
local yr   2024
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data`yr'.csv" ///
     "$raw/chr`yr'.csv", replace
import delimited "$raw/chr`yr'.csv", clear varnames(1)

* ==================== Checks on what the text says =================
confirm file "$raw/chr2024.csv"
assert _N == 3196
assert c(k) == 770
* the label row, one national row, 51 state rows, 3,143 counties (Exercise 3)
count if countyfipscode == "000" & statefipscode == "00"
assert r(N) == 1
count if countyfipscode == "000" & statefipscode != "00" & _n > 1
assert r(N) == 51
count if countyfipscode != "000" & _n > 1
assert r(N) == 3143
* 27 Texas counties flagged unreliable; Cochran 13,493 on 58 deaths, 9,037 to 19,379; Red River 14,375 to 20,308
ds prematuredeathflag0*
local f : word 1 of `r(varlist)'
count if stateabbreviation == "TX" & countyfipscode != "000" & `f' == "1"
assert r(N) == 27
gen long _row = _n
summarize _row if stateabbreviation == "TX" & name == "Cochran County", meanonly
local c = r(min)
summarize _row if stateabbreviation == "TX" & name == "Red River County", meanonly
local r = r(min)
drop _row
assert round(real(prematuredeathrawvalue[`c'])) == 13493 & real(prematuredeathnumerator[`c']) == 58
assert round(real(prematuredeathcilow[`c'])) == 9037 & round(real(prematuredeathcihigh[`c'])) == 19379
assert round(real(prematuredeathcilow[`r'])) == 14375 & round(real(prematuredeathcihigh[`r'])) == 20308

display as result "VALIDATION PASSED: 22_ch_04"
