* ----------------------------------------------------------------------------
* Validation script 0068: 12_ch_11__claim2
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 365 (Chapter 2)
* Claim: prose claim (audit 2026-12-05): Text: opening the same log twice
* fails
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
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
log using a.smcl, name(mylog) replace

* ==================== The block as printed =========================
* The text says this block stops with r(604).
capture noisily {
log using a.smcl, name(mylog) replace
}
assert _rc == 604
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 12_ch_11__claim2"
