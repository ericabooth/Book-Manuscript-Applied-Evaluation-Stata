* ----------------------------------------------------------------------------
* Validation script 0046: 12_ch_06__claim2
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
* Claim: margin: a fresh build and a rebuild that convert and append two CSVs
* leave the data in memory as they were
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

* -- setup for this block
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
sysuse auto, clear
datasignature
local sig "`r(datasignature)'"

* ==================== The block as printed =========================
projectbuilder Midsession, data("drop")
projectbuilder Midsession, rebuild

* ==================== Checks on what the text says =================
assert r(nraw) == 2 & r(nconverted) == 2 & r(rebuilt) == 1
confirm file "Midsession/02_cleaned/Midsession_analytic.dta"
datasignature
assert "`r(datasignature)'" == "`sig'"
assert _N == 74 & c(filename) != ""

display as result "VALIDATION PASSED: 12_ch_06__claim2"
