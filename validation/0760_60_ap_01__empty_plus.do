* ----------------------------------------------------------------------------
* Validation script 0760: 60_ap_01__empty_plus
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 73 (Appendices)
* Variant: the loop installs all eighteen packages into an empty PLUS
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install datadictionary, replace
ssc install editanything, replace
ssc install googlechart, replace
ssc install importr, replace
ssc install mergemap, replace
ssc install nearmrg, replace
ssc install projectbuilder, replace
ssc install reshapehelper, replace
ssc install srctag, replace
ssc install statashiny, replace
ssc install statplot, replace
ssc install surveymap, replace
ssc install usepackage, replace
ssc install validemail, replace
ssc install webapi, replace
ssc install writeinput, replace

* -- setup for this block
capture mkdir "$VALDIR/plus_empty"
capture mkdir "$VALDIR/personal_empty"
sysdir set PLUS "$VALDIR/plus_empty/"
sysdir set PERSONAL "$VALDIR/personal_empty/"

* ==================== The block as printed =========================
foreach pkg in webapi googlechart statashiny            ///
    projectbuilder combineall convertanything           ///
    datadictionary reshapehelper statplot srctag        ///
    surveymap nearmrg validemail writeinput             ///
    editanything usepackage importr mergemap {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}

* ==================== Checks on what the text says =================
foreach p in webapi googlechart statashiny projectbuilder combineall convertanything datadictionary reshapehelper statplot srctag surveymap nearmrg validemail writeinput editanything usepackage importr mergemap {
    findfile `p'.ado
    assert strpos(`"`r(fn)'"', "plus_empty") > 0
}

display as result "VALIDATION PASSED: 60_ap_01__empty_plus"
