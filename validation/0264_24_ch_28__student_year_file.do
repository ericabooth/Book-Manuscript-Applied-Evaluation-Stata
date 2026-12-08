* ----------------------------------------------------------------------------
* Validation script 0264: 24_ch_28__student_year_file
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 741 (Chapter 6)
* Variant: text: on the two-year roster isid studentid stops with r(459)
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
set obs 400
generate long studentid = 1000 + _n
generate int schoolyear = 2025
expand 2
bysort studentid: replace schoolyear = 2023 + _n

* ==================== The block as printed =========================
* The text says this block stops with r(459).
capture noisily {
isid studentid                  // one row per student?
isid studentid schoolyear       // one row per student-year?
duplicates report studentid     // if not, how bad is it?
}
assert _rc == 459
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
assert _N == 800

display as result "VALIDATION PASSED: 24_ch_28__student_year_file"
