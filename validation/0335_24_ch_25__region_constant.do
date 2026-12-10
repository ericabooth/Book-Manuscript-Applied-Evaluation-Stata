* ----------------------------------------------------------------------------
* Validation script 0335: 24_ch_25__region_constant
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 592 (Chapter 6)
* Variant: box: a variable constant within each unit stays a single column
* when you go wide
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
ssc install reshapehelper, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
clear
input int site int year served str5 region
101 2021 120 "N"
101 2022 145 "N"
102 2021 90 "E"
102 2022 110 "E"
end

* ==================== The block as printed =========================
reshapehelper

* ==================== Checks on what the text says =================
assert "`r(cmd)'" == "reshape wide served, i(site) j(year)"
$reshapehelper_cmd
assert _N == 2
confirm variable region
capture confirm variable region2021
assert _rc

display as result "VALIDATION PASSED: 24_ch_25__region_constant"
