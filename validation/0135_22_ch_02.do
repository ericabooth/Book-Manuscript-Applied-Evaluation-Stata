* ----------------------------------------------------------------------------
* Validation script 0135: 22_ch_02
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 74 (Chapter 4)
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

* ==================== The block as printed =========================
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

* ==================== Checks on what the text says =================
confirm file "cars/cars_2019.csv"
confirm file "cars/cars_2020.csv"
confirm file "map.csv"
* the folder contains only these two files
local f : dir "cars" files "*"
assert `: word count `f'' == 2
mata: st_local("d", strofreal(direxists("built")))
assert `d'
preserve
import delimited using "map.csv", varnames(1) clear stringcols(_all)
assert _N == 1
confirm variable oldname newname firstyear lastyear
assert oldname == "price_usd" & newname == "price" & firstyear == "2020" & lastyear == ""
* text: in which the 2020 file renames price to price_usd
import delimited using "cars/cars_2019.csv", varnames(1) clear
confirm variable price
assert _N == 74
import delimited using "cars/cars_2020.csv", varnames(1) clear
confirm variable price_usd
capture confirm variable price
assert _rc
assert _N == 74
restore

display as result "VALIDATION PASSED: 22_ch_02"
