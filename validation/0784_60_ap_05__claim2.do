* ----------------------------------------------------------------------------
* Validation script 0784: 60_ap_05__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 196 (Appendices)
* Claim: Appendix D: the loop visits 2012 to 2019 and 2021 to 2025, thirteen
* yearly files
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

* ==================== The block as printed =========================
local ys
foreach y of numlist 2012/2019 2021/2025 {
    local ys `ys' `y'
}
display "`ys'"

* ==================== Checks on what the text says =================
assert "`ys'" == "2012 2013 2014 2015 2016 2017 2018 2019 2021 2022 2023 2024 2025"
assert `: word count `ys'' == 13

display as result "VALIDATION PASSED: 60_ap_05__claim2"
