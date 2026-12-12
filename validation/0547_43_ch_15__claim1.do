* ----------------------------------------------------------------------------
* Validation script 0547: 43_ch_15__claim1
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 352 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): exercise 4: expecting 52 rows stops
* with an assertion error (CSV stands in for the read-back)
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
global output "$VALDIR/output"
capture mkdir "$output"

* -- setup for this block
import delimited using "$BOOKROOT/code/data/chr_states_2025.csv", varnames(1) clear

* ==================== The block as printed =========================
* The text says this block stops with r(9).
capture noisily {
assert _N == 52
}
assert _rc == 9
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 43_ch_15__claim1"
