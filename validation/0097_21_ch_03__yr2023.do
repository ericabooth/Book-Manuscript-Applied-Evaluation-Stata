* ----------------------------------------------------------------------------
* Validation script 0097: 21_ch_03__yr2023
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 101 (Chapter 3)
* Variant: text: changing 2022 to 2023 in sub() adds the 2023 point to the
* series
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
ssc install educationdata, replace
ssc install libjson, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
if c(os) != "Windows" {
    capture mkdir "~/.local"
    capture mkdir "~/.local/share"
}
global figures "$VALDIR/figures"
capture mkdir "$figures"
local _ck : env CENSUSKEY
if `"$censuskey"' == "" global censuskey `"`_ck'"'
global API_TOKEN "test_token_123"

* ==================== The block as printed =========================
educationdata using "district ccd enrollment", ///
    sub(year=2015:2023 grade=99 fips=48) clear
assert grade == 99
drop if missing(enrollment) | enrollment < 0
collapse (sum) enrollment (count) n_dist=enrollment, ///
    by(year) fast
format enrollment %12.0fc
list year enrollment n_dist, clean noobs abbreviate(10)

* ==================== Checks on what the text says =================
assert _N == 9
sort year
assert year[9] == 2023
assert inrange(n_dist[9], 1150, 1260) & enrollment[9] > 5e6

display as result "VALIDATION PASSED: 21_ch_03__yr2023"
