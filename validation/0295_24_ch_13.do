* ----------------------------------------------------------------------------
* Validation script 0295: 24_ch_13
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 408 (Chapter 6)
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

* Packages this block uses, installed into the empty folder above
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
capture mkdir "drop"
set seed 20260808
quietly {
    clear
    set obs 40
    generate int  id    = _n
    generate wage  = round(18 + 6 * runiform(), .01)
    generate hours = round(28 + 14 * runiform())
    export delimited using "drop/wages_2019.csv", replace
    replace wage  = round(wage  * 1.03, .01)
    replace hours = min(hours + 1, 40)
    export excel using "drop/wages_2020.xlsx", firstrow(variables) replace
    replace wage = round(wage * 1.04, .01)
    rename hours hrs_weekly            // the 2021 release renames the column
    save "drop/wages_2021.dta", replace
}

* ==================== The block as printed =========================
projectbuilder TWCwages, data("drop")                        ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)

* ==================== Checks on what the text says =================
if $VAL_BLKRC == 0 assert r(nraw) == 3
local brc = _rc
if `brc' == 0 assert r(nraw) == 3
if `brc' == 602 {
projectbuilder TWCwages, data("drop") rebuild                ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)
    assert r(rebuilt) == 1
}
confirm file "TWCwages/02_cleaned/TWCwages_analytic.dta"
local f : dir "TWCwages/01_raw/_converted" files "*.dta"
assert `: word count `f'' == 3

display as result "VALIDATION PASSED: 24_ch_13"
