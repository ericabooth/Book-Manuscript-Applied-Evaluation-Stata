* ----------------------------------------------------------------------------
* Validation script 0148: 22_ch_04__claim2
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 111 (Chapter 4)
* Claim: Exercise 2: rerun the chain with yr 2025; the pull and the cleaning
* still run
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
local yr   2025
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data`yr'.csv" ///
     "$raw/chr`yr'.csv", replace
import delimited "$raw/chr`yr'.csv", clear varnames(1)
drop in 1                                  // the label row
rename prematuredeathrawvalue    yrslost
rename childreninpovertyrawvalue childpov
rename uninsuredrawvalue         uninsured
rename digitfipscode             fips
rename stateabbreviation         state
keep fips state name yrslost childpov uninsured
destring yrslost childpov uninsured, replace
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
assert !missing(need[1])

display as result "VALIDATION PASSED: 22_ch_04__claim2"
