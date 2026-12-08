* ----------------------------------------------------------------------------
* Validation script 0604: 60_ap_07
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 250 (Appendices)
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
* -- earlier block 60_ap_06 (60_appendices.tex:238)
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data2024.csv" "chr_2024.csv", replace
import delimited "chr_2024.csv", clear varnames(1) ///
    case(lower) stringcols(1 2 3)

* ==================== The block as printed =========================
drop in 1
keep if countyfipscode != "000"
rename (prematuredeathrawvalue childreninpovertyrawvalue ///
    uninsuredrawvalue stateabbreviation) ///
    (ypll childpov unins state)
destring ypll childpov unins, replace force
replace childpov = childpov*100
replace unins = unins*100
drop if missing(ypll, childpov, unins)

* ==================== Checks on what the text says =================
assert _N == 3088
assert countyfipscode != "000"
confirm numeric variable ypll childpov unins
summarize unins
assert r(max) > 1 & r(max) <= 100
summarize childpov
assert r(max) > 1 & r(max) <= 100

display as result "VALIDATION PASSED: 60_ap_07"
