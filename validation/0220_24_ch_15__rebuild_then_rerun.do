* ----------------------------------------------------------------------------
* Validation script 0220: 24_ch_15__rebuild_then_rerun
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 428 (Chapter 6)
* Variant: text: 'To rerun this step later, run the projectbuilder call again
* with the rebuild option first'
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
tempname mh
file open `mh' using "renames.csv", write text replace
file write `mh' "oldname,newname,firstyear,lastyear" _n
file write `mh' "hrs_weekly,hours,2021,2021" _n
file close `mh'
projectbuilder TWCwages, data("drop") rebuild                ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
combineall using "TWCwages/02_cleaned/TWCwages_analytic", cmethod(append) directory("TWCwages/01_raw/_converted") filetype(dta) map("renames.csv") replace
* the second run, as the text says to do it: rebuild first
projectbuilder TWCwages, data("drop") rebuild                ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
count if missing(hours)
assert r(N) == 40

* ==================== The block as printed =========================
type renames.csv
combineall using "TWCwages/02_cleaned/TWCwages_analytic",   ///
      cmethod(append) directory("TWCwages/01_raw/_converted") ///
      filetype(dta) map("renames.csv") replace

* ==================== Checks on what the text says =================
capture frame drop _chk
frame create _chk
frame _chk {
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
assert _N == 120 & c(k) == 4
count if missing(hours)
assert r(N) == 0
confirm variable year
forvalues y = 2019/2021 {
    count if year == `y'
    assert r(N) == 40
}
local s : char hours[source]
assert strpos(`"`s'"', "hrs_weekly") > 0
}
frame drop _chk

display as result "VALIDATION PASSED: 24_ch_15__rebuild_then_rerun"
