* ----------------------------------------------------------------------------
* Validation script 0093: 22_ch_03__claim5
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 87 (Chapter 4)
* Claim: text: keep the map CSV outside directory(), or combineall treats the
* map as an input file; log: could not extract a 4-digit year from filename
* map.csv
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
* -- earlier block 22_ch_02 (22_ch04.tex:71)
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

* ==================== The block as printed =========================
* The text says this block stops with r(198).
capture noisily {
* the map kept inside the directory() folder
copy "map.csv" "cars/map.csv", replace
combineall using "built/cars_panel", cmethod(append) directory("cars/") map("cars/map.csv") replace
use "built/cars_panel.dta", clear
}
assert _rc == 198
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 22_ch_03__claim5"
