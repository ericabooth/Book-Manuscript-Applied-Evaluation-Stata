* ----------------------------------------------------------------------------
* Validation script 0137: 22_ch_03__stray_file_in_raw
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 90 (Chapter 4)
* Variant: text: the folder contains only these two files, because combineall
* stacks every CSV it finds; a file in raw/ is not picked up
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

* -- setup for this block
* a stray CSV in raw/ (the chapter's download folder), as after the CHR block
preserve
sysuse census, clear
export delimited using "$raw/chr2024.csv", replace
restore

* ==================== The block as printed =========================
combineall using "built/cars_panel",        ///
    cmethod(append) directory("cars/")      ///
    map("map.csv") replace
use "built/cars_panel.dta", clear
char list price[source]
tabulate year

* ==================== Checks on what the text says =================
confirm file "$raw/chr2024.csv"
assert _N == 148
count if year == 2019
assert r(N) == 74
count if year == 2020
assert r(N) == 74
count if !inlist(year, 2019, 2020)
assert r(N) == 0
assert "`: char price[source]'" == "price_usd (cars_2020.csv, 2020)"

display as result "VALIDATION PASSED: 22_ch_03__stray_file_in_raw"
