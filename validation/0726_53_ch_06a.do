* ----------------------------------------------------------------------------
* Validation script 0726: 53_ch_06a
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 271 (Chapter 15)
* Runs the block as printed, then checks the text's claims about it.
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
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace force
net install tripcheck, from("https://raw.githubusercontent.com/ericabooth/tripcheck-stata-public/main/") replace force

* ==================== The block as printed =========================
local gh "https://raw.githubusercontent.com/ericabooth"
local rs "`gh'/rateshrink-stata-public/v0.1.3"
foreach f in rateshrink.ado test_rateshrink.do ///
    rateshrink_faults.txt {
    copy "`rs'/`f'" `f', replace
}
tripcheck code using rateshrink.ado, ///
    tests(test_rateshrink.do) faults(rateshrink_faults.txt)

* ==================== Checks on what the text says =================
assert r(N) == 5 & r(caught) == 5

display as result "VALIDATION PASSED: 53_ch_06a"
