* ----------------------------------------------------------------------------
* Validation script 0150: 23_ch_13__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 377 (Chapter 5)
* Claim: text: nonresponse stops with an error if a category has no responders
* to rake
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


* -- setup for this block
clear
set seed 20260704
set obs 2000
gen byte region = 1 + (runiform() > 0.5)
gen byte young  = runiform() < 0.4
gen byte resp   = runiform() < (0.55 - 0.25*young + 0.10*(region==2))
label define reg 1 "North" 2 "South"
label values region reg
adopath ++ "$BOOKROOT/code/nonresponse"

* ==================== The block as printed =========================
* The text says this block stops with r(459).
capture noisily {
replace resp = 0 if young == 1
nonresponse resp, frame(region young) generate(w2) nomodel
}
assert _rc == 459
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 23_ch_13__claim1"
