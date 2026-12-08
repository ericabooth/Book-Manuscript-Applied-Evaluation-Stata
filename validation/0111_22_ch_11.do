* ----------------------------------------------------------------------------
* Validation script 0111: 22_ch_11
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 299 (Chapter 4)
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

* -- setup for this block
copy "$BOOKROOT/code/appendix_d/prams/PRAMS-MCH-Indicators-2022-508.xlsx" "PRAMS-MCH-Indicators-2022-508.xlsx", replace
global data "."
global out "."
global fname "PRAMS-MCH-Indicators-2022-508.xlsx"

* ==================== The block as printed =========================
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

* ==================== Checks on what the text says =================
assert _N == 32
confirm numeric variable dep_before dep_before_lo dep_before_hi
assert !missing(dep_before, dep_before_lo, dep_before_hi)
assert dep_before_lo <= dep_before & dep_before <= dep_before_hi
count if strpos(state, "Sites aggregated")
assert r(N) == 0
isid state
capture confirm variable N_unwt
assert _rc
capture confirm variable n_unwt
assert _rc
confirm file "$out/prams22_master.dta"
preserve
use "$out/prams22_master.dta", clear
assert _N == 32
confirm numeric variable dep_before dep_before_lo dep_before_hi
restore

display as result "VALIDATION PASSED: 22_ch_11"
