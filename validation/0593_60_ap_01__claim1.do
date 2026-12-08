* ----------------------------------------------------------------------------
* Validation script 0593: 60_ap_01__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 70 (Appendices)
* Claim: Appendix A: googlechart, googlesheets, and sparkta2 need Stata 17 or
* later (each declares version 17.0)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata 17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
ssc install googlechart, replace
net install googlesheets, from("https://raw.githubusercontent.com/ericabooth/googlesheets-stata-public/main/") replace force
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

* ==================== The block as printed =========================
foreach p in googlechart googlesheets sparkta2 {
    findfile `p'.ado
    mata: L = cat(st_global("r(fn)"))
    mata: L = select(L, substr(strtrim(L), 1, 8) :== "version ")
    mata: st_local("v", tokens(strtrim(L[1]))[2])
    display "`p': version `v'"
    assert `v' == 17
}

display as result "VALIDATION PASSED: 60_ap_01__claim1"
