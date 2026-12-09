* ----------------------------------------------------------------------------
* Validation script 0552: 52_ch_08__claim1
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 221 (Chapter 14)
* Claim: exercise 4: the agriculture total of 17 less the visible 14 recovers
* the hidden 3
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
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse nlsw88, clear
count if industry == 1
local tot = r(N)
count if industry == 1 & collgrad == 0
local ng = r(N)
display "hidden graduate cell = " `tot' - `ng'
count if industry == 1 & collgrad == 1
assert r(N) == `tot' - `ng' & `tot' == 17 & `ng' == 14 & r(N) == 3

display as result "VALIDATION PASSED: 52_ch_08__claim1"
