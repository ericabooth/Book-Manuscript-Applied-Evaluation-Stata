* ----------------------------------------------------------------------------
* Validation script 0051: 21_ch_01__claim3
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 71 (Chapter 3)
* Claim: prose claim (audit 2026-12-05): Text: getcensus stops without a key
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

* -- setup for this block
global censuskey ""

* ==================== The block as printed =========================
* The text says this block stops with r(198).
capture noisily {
getcensus B19013, years(2023) geography(state) clear
}
assert _rc == 198
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 21_ch_01__claim3"
