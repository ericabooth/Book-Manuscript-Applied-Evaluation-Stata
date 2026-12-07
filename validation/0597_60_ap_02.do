* ----------------------------------------------------------------------------
* Validation script 0597: 60_ap_02
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 84 (Appendices)
* Runs the block as printed, then checks the text's claims about it.
* Run with run_all.sh, which starts this file in a new empty folder and
* sets BOOKROOT to the book repository. The script passes only if it
* reaches its last line.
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
local py : env VALIDATION_PYTHON
if `"`py'"' != "" & c(stata_version) < 17 capture python set exec `"`py'"'
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata 17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

* ==================== The block as printed =========================
local gh "https://raw.githubusercontent.com/ericabooth"
net install sparkta2, ///
    from("`gh'/sparkta2-stata-public/main/") replace force

* ==================== Checks on what the text says =================
which sparkta2

display as result "VALIDATION PASSED: 60_ap_02"
