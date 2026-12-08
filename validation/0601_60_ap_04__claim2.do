* ----------------------------------------------------------------------------
* Validation script 0601: 60_ap_04__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 161 (Appendices)
* Claim: prose claim (audit 2026-12-05): text (Appendix D): "about 0.34 in the
* bivariate model, shrinks to about 0.05 with smoking added, and turns
* negative, at about -0.24"; "the correlation between pre-pregnancy smoking
* and pre-pregnancy depression is about 0.72"; figures and a log (paths may be
* written wi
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
ssc install coefplot, replace
ssc install estout, replace

* ==================== The block as printed =========================
capture mkdir prams
copy "$BOOKROOT/code/appendix_d/prams/PRAMS-MCH-Indicators-2022-508.xlsx" "prams/PRAMS-MCH-Indicators-2022-508.xlsx", replace
copy "$BOOKROOT/code/appendix_d/prams/prams_2022_analysis.do" "prams/prams_2022_analysis.do", replace
cd prams
do prams_2022_analysis.do
cd "$VALDIR"

* ==================== Checks on what the text says =================
confirm file "prams/prams_2022_analysis.log"
foreach k in 1 2 3 4 5 6 7 {
    local f : dir "prams/output_2022" files "fig`k'_*.png"
    assert `"`f'"' != ""
}
estimates restore m1
assert abs(_b[ins_none_before] - 0.34) < 0.005
estimates restore m2
assert abs(_b[ins_none_before] - 0.05) < 0.005
estimates restore m3
assert abs(_b[ins_none_before] + 0.24) < 0.005
use "prams/output_2022/prams22_master.dta", clear
assert _N == 32
correlate smoke_before dep_before
assert abs(r(rho) - 0.72) < 0.005

display as result "VALIDATION PASSED: 60_ap_04__claim2"
