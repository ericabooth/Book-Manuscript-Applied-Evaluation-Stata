* ----------------------------------------------------------------------------
* Validation script 0101: 22_ch_06
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 137 (Chapter 4)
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

* ==================== The block as printed =========================
drop in 1                                  // the label row
rename prematuredeathrawvalue    yrslost
rename childreninpovertyrawvalue childpov
rename uninsuredrawvalue         uninsured
rename digitfipscode             fips
rename stateabbreviation         state
keep fips state name yrslost childpov uninsured
destring yrslost childpov uninsured, replace

* ==================== Checks on what the text says =================
assert _N == 3195
confirm numeric variable yrslost childpov uninsured
confirm string variable fips state name
assert strlen(fips) == 5
assert inrange(childpov, 0, 1) if !missing(childpov)
assert inrange(uninsured, 0, 1) if !missing(uninsured)
assert "`: variable label yrslost'" == "Premature Death raw value"
* statewide values quoted in the text and the table: 7,875 years, 19.2% child poverty, 20.3% uninsured
summarize yrslost if state == "TX" & name == "Texas", meanonly
assert round(r(mean)) == 7875
summarize childpov if state == "TX" & name == "Texas", meanonly
assert abs(100*r(mean) - (19.2)) <= .05
summarize uninsured if state == "TX" & name == "Texas", meanonly
assert abs(100*r(mean) - (20.3)) <= .05

display as result "VALIDATION PASSED: 22_ch_06"
