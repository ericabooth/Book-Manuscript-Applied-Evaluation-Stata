* ----------------------------------------------------------------------------
* Validation script 0561: 52_ch_12__claim1
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 342 (Chapter 14)
* Claim: box: CSV and TXT only, first 25 lines by default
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

* -- setup for this block
adopath ++ "$BOOKROOT/code/rawsweep"

* ==================== The block as printed =========================
capture mkdir "rs"
foreach f in a.txt b.csv c.dta {
    capture erase "rs/`f'"
}
file open h using "rs/a.txt", write replace
file write h "id note" _n "1 call 512-555-0173" _n
file close h
file open h using "rs/b.csv", write replace
file write h "id,note" _n
forvalues i = 1/28 {
    file write h "`i',ok" _n
}
file write h `"29,"call 512-555-0173""' _n
file close h
sysuse auto, clear
save "rs/c.dta", replace
rawsweep, directory("rs") pii clear

* ==================== Checks on what the text says =================
return list
assert r(files) == 2 & r(flagged) == 1
rawsweep, directory("rs") pii clear sample(40)
assert r(flagged) == 2

display as result "VALIDATION PASSED: 52_ch_12__claim1"
