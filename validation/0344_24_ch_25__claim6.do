* ----------------------------------------------------------------------------
* Validation script 0344: 24_ch_25__claim6
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 589 (Chapter 6)
* Claim: box: reshapehelper honors an xtset, tsset, or svyset declaration when
* choosing i (undeclared it picks grp; each declaration of psu makes it pick
* psu)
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
input int grp int psu int year served
1 7 2021 120
1 7 2022 145
2 9 2021 90
2 9 2022 110
3 5 2021 70
3 5 2022 75
end

* ==================== The block as printed =========================
reshapehelper
local c0 "`r(cmd)'"
svyset psu
reshapehelper
local c1 "`r(cmd)'"
svyset, clear
xtset psu year
reshapehelper
local c2 "`r(cmd)'"
xtset, clear
tsset psu year
reshapehelper
local c3 "`r(cmd)'"

* ==================== Checks on what the text says =================
assert "`c0'" == "reshape wide served, i(grp) j(year)"
assert "`c1'" == "reshape wide served, i(psu) j(year)"
assert "`c2'" == "reshape wide served, i(psu) j(year)"
assert "`c3'" == "reshape wide served, i(psu) j(year)"

display as result "VALIDATION PASSED: 24_ch_25__claim6"
