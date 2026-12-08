* ----------------------------------------------------------------------------
* Validation script 0055: 21_ch_03
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 101 (Chapter 3)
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
    sub(year=2015:2022 grade=99 fips=48) clear
assert grade == 99
drop if missing(enrollment) | enrollment < 0
collapse (sum) enrollment (count) n_dist=enrollment, ///
    by(year) fast
format enrollment %12.0fc
list year enrollment n_dist, clean noobs abbreviate(10)

* ==================== Checks on what the text says =================
preserve
capture noisily {
sort year
assert enrollment[8] > enrollment[5]
* prose claim (audit 2026-12-05): Text: 2022 above the 2019 level
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
assert _N == 8
sort year
summarize n_dist
assert r(min) == 1203 & r(max) == 1214
assert abs((enrollment[5] - enrollment[1])/4 - 48000) < 1500
assert abs(enrollment[5] - enrollment[6] - 123000) < 1500
assert abs(100*(enrollment[5] - enrollment[6])/enrollment[5] - 2.2) < 0.05
assert abs(enrollment[8]/1e6 - 5.52) < 0.005

display as result "VALIDATION PASSED: 21_ch_03"
