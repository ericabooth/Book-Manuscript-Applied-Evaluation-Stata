* ----------------------------------------------------------------------------
* Validation script 0613: 60_ap_04
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 164 (Appendices)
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

* -- setup for this block
cd "$VALDIR"
global data "$BOOKROOT/code/appendix_d/prams"
global out "$VALDIR/output_2022"
global fname "PRAMS-MCH-Indicators-2022-508.xlsx"
capture mkdir "$out"
import excel using "$data/$fname", ///
    sheet("Depression") cellrange(A4:F36) clear

rename (A B C D E F) (state N_unwt n_unwt dep_before dep_before_lo dep_before_hi)
drop N_unwt n_unwt
drop if state == "Sites aggregated*"   // a literal *, not a wildcard
foreach v of varlist dep_before dep_before_lo dep_before_hi {
    destring `v', replace force
}
save "$out/prams22_master.dta", replace

* ==================== The block as printed =========================
import excel using "$data/$fname", ///
    sheet("Depression") cellrange(A39:D71) clear
rename (A D) (state dep_during)
drop B C
drop if state == "Sites aggregated*"   // a literal *, not a wildcard
destring dep_during, replace force
merge 1:1 state using "$out/prams22_master.dta", nogen
save "$out/prams22_master.dta", replace

* ==================== Checks on what the text says =================
assert _N == 32
confirm numeric variable dep_during dep_before
isid state
use "$out/prams22_master.dta", clear
assert _N == 32
confirm numeric variable dep_during dep_before
isid state

display as result "VALIDATION PASSED: 60_ap_04"
