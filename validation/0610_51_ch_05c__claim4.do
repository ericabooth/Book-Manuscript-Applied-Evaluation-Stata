* ----------------------------------------------------------------------------
* Validation script 0610: 51_ch_05c__claim4
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 206 (Chapter 13)
* Claim: text (51_ch13.tex:170): tripcheck leaves your files and the data in
* memory unchanged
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
net install tripcheck, from("https://raw.githubusercontent.com/ericabooth/tripcheck-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* -- setup for this block
    file open f using "110_checks.do", write replace text
    file write f "* 110_checks.do  (checks on the raw data)" _n
    file write f "isid idcode" _n
    file write f "assert _N == 2246" _n
    file write f "assert wage > 0" _n
    file write f "assert inlist(married, 0, 1)" _n
    file close f
sysuse nlsw88, clear
datasignature set, reset
checksum 110_checks.do
global ck110 = r(checksum)
local fs : dir . files "*"
global files0 `"`fs'"'

* ==================== The block as printed =========================
tripcheck data using 110_checks.do, auto vars(wage)

* ==================== Checks on what the text says =================
assert r(N) == 8 & r(caught) == 6
* the data in memory: same values, names, and order as before the run
datasignature confirm
* the checks file and the folder
checksum 110_checks.do
assert r(checksum) == $ck110
local fs : dir . files "*"
assert `"`fs'"' == `"$files0"'

display as result "VALIDATION PASSED: 51_ch_05c__claim4"
