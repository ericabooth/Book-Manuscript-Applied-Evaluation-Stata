* ----------------------------------------------------------------------------
* Validation script 0697: 52_ch_10__claim1
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 308 (Chapter 14)
* Claim: text: coarsening gives one 'other goods' column of 44 nongraduates
* and 6 graduates (code: ch14_kanon.do part 5)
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
keep if industry<=4
gen byte goods2 = cond(industry==4, 2, 1)
tabulate collgrad goods2

* ==================== Checks on what the text says =================
count if goods2 == 1 & collgrad == 0
assert r(N) == 44
count if goods2 == 1 & collgrad == 1
assert r(N) == 6

display as result "VALIDATION PASSED: 52_ch_10__claim1"
