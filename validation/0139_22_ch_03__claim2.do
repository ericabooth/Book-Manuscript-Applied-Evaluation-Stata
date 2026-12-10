* ----------------------------------------------------------------------------
* Validation script 0139: 22_ch_03__claim2
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 90 (Chapter 4)
* Claim: Exercise 6 as printed: price and mpg in all three years; mpg[source]
* names the 2021 file; write replace drops the header and combineall stops
* with r(198)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"
* -- earlier block 22_ch_02 (22_ch04.tex:74)
sysuse auto, clear
capture mkdir cars
capture mkdir built
export delimited using "cars/cars_2019.csv", replace
rename price price_usd
export delimited using "cars/cars_2020.csv", replace
file open map using "map.csv", write replace
file write map "oldname,newname,firstyear,lastyear" _n
file write map "price_usd,price,2020," _n
file close map
* -- earlier block 22_ch_03 (22_ch04.tex:90)
combineall using "built/cars_panel",        ///
    cmethod(append) directory("cars/")      ///
    map("map.csv") replace
use "built/cars_panel.dta", clear
char list price[source]
tabulate year

* ==================== The block as printed =========================
* Exercise 6 as printed: export the third vintage as cars/cars_2021.csv
sysuse auto, clear
rename price price_usd
rename mpg mpg_city
export delimited using "cars/cars_2021.csv", replace
file open map using map.csv, write append
file write map "mpg_city,mpg,2021," _n
file close map
combineall using "built/cars_panel",        ///
    cmethod(append) directory("cars/")      ///
    map("map.csv") replace
use "built/cars_panel.dta", clear
char list price[source]
tabulate year
char list mpg[source]

* ==================== Checks on what the text says =================
assert _N == 222
foreach y in 2019 2020 2021 {
    count if year == `y'
    assert r(N) == 74
    count if year == `y' & (missing(price) | missing(mpg))
    assert r(N) == 0
}
assert "`: char mpg[source]'" == "mpg_city (cars_2021.csv, 2021)"
capture confirm variable mpg_city
assert _rc
capture confirm variable price_usd
assert _rc
* the text: write replace would erase the header row (and combineall then stops, r(198))
file open map using map.csv, write replace
file write map "mpg_city,mpg,2021," _n
file close map
file open map using map.csv, read
file read map line
file close map
assert `"`line'"' == "mpg_city,mpg,2021,"
capture noisily combineall using "built/cars_panel",        ///
    cmethod(append) directory("cars/")      ///
    map("map.csv") replace
assert _rc == 198

display as result "VALIDATION PASSED: 22_ch_03__claim2"
