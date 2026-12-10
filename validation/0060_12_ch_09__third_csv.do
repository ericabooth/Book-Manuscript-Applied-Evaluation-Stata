* ----------------------------------------------------------------------------
* Validation script 0060: 12_ch_09__third_csv
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 302 (Chapter 2)
* Variant: text: a rebuild after a third CSV arrives reconverts 01_raw/ and
* reappends all three files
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

* Packages this block uses, installed into the empty folder above
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"
* -- earlier block 12_ch_06 (12_ch02.tex:237)
local demo "$VALDIR"
capture mkdir "`demo'/drop"
clear
input str12 dept double total_spend
"Health"      1250000
"Parks"        640000
"Libraries"    410000
"Transport"   2300000
end
gen int fy = 2024
export delimited using "`demo'/drop/budget_fy2024.csv", replace
replace fy = 2025
replace total_spend = round(total_spend*1.03)
export delimited using "`demo'/drop/budget_fy2025.csv", replace
clear
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)

* -- setup for this block
preserve
clear
input str12 dept double total_spend
"Health" 1300000
"Parks" 660000
"Libraries" 420000
"Transport" 2400000
end
gen int fy = 2026
export delimited using "CountyBudgets/01_raw/budget_fy2026.csv", replace
restore

* ==================== The block as printed =========================
projectbuilder CountyBudgets, rebuild

* ==================== Checks on what the text says =================
assert r(nraw) == 3 & r(nconverted) == 3 & r(rebuilt) == 1
confirm file "CountyBudgets/01_raw/_converted/budget_fy2026.dta"
_return hold _zz09
preserve
use "CountyBudgets/02_cleaned/CountyBudgets_analytic.dta", clear
count if fy == 2026
local n26 = r(N)
local nall = _N
restore
_return restore _zz09
assert `nall' == 12 & `n26' == 4

display as result "VALIDATION PASSED: 12_ch_09__third_csv"
