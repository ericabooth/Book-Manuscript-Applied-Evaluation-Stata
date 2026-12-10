* ----------------------------------------------------------------------------
* Validation script 0082: 21_ch_01
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 71 (Chapter 3)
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
ssc install getcensus, replace
ssc install jsonio, replace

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
* one-time, in profile.do:  global censuskey "YOUR_KEY"
getcensus B19013, years(2019/2023) sample(5) ///
    geography(county) statefips(48) clear

* ==================== Checks on what the text says =================
confirm numeric variable b19013_001e
assert _N == 5*254
assert inlist(year, 2019, 2020, 2021, 2022, 2023)

display as result "VALIDATION PASSED: 21_ch_01"
