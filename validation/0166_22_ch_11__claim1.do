* ----------------------------------------------------------------------------
* Validation script 0166: 22_ch_11__claim1
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 302 (Chapter 4)
* Claim: text: the printed block is the first block of the PRAMS do-file; same
* data either way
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

* -- setup for this block
copy "$BOOKROOT/code/appendix_d/prams/PRAMS-MCH-Indicators-2022-508.xlsx" "PRAMS-MCH-Indicators-2022-508.xlsx", replace
global data "."
global out "."
global fname "PRAMS-MCH-Indicators-2022-508.xlsx"
import excel using "$data/$fname", ///
    sheet("Depression") cellrange(A4:F36) clear
rename (A B C D E F) ///
    (state N_unwt n_unwt dep_before dep_before_lo dep_before_hi)
drop N_unwt n_unwt
drop if state == "Sites aggregated*"   // a literal *, not a wildcard
foreach v of varlist dep_before dep_before_lo dep_before_hi {
    destring `v', replace force
}
save "$out/prams22_master.dta", replace
copy "$out/prams22_master.dta" "printed_1a.dta", replace
* the do-file's own block 1a, pasted from prams_2022_analysis.do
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
* compare the do-file's own block 1a (run in pre) with the printed block's file
assert _N == 32
ds
local v1 `r(varlist)'
preserve
use printed_1a.dta, clear
ds
assert "`r(varlist)'" == "`v1'"
restore
cf _all using printed_1a.dta, all

display as result "VALIDATION PASSED: 22_ch_11__claim1"
