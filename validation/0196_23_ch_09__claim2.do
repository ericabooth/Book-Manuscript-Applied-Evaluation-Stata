* ----------------------------------------------------------------------------
* Validation script 0196: 23_ch_09__claim2
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 217 (Chapter 5)
* Claim: surveytracker box (just before this section): it appends one
* wave-tagged block per call and stops with an error if you log the same wave
* twice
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
adopath ++ "$BOOKROOT/code/surveytracker"

* ==================== The block as printed =========================
* The text says this block stops with r(110).
capture noisily {
sysuse auto, clear
keep price mpg foreign
capture erase trk.dta
surveytracker using trk.dta, wave(2026w1)
label variable mpg "Mileage, EPA revised"
surveytracker using trk.dta, wave(2026w2)
surveytracker using trk.dta, wave(2026w1)
}
assert _rc == 110
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 23_ch_09__claim2"
