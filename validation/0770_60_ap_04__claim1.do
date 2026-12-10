* ----------------------------------------------------------------------------
* Validation script 0770: 60_ap_04__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 167 (Appendices)
* Claim: text: none of the three uninsurance estimates distinguishable from
* zero; full model smoking +, Medicaid -; seven figures, master .dta/.csv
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
capture mkdir prams_p
copy "$BOOKROOT/code/appendix_d/prams/PRAMS-MCH-Indicators-2022-508.xlsx" "prams_p/PRAMS-MCH-Indicators-2022-508.xlsx", replace
copy "$BOOKROOT/code/appendix_d/prams/prams_2022_analysis.do" "prams_p/prams_2022_analysis.do", replace
cd prams_p
do prams_2022_analysis.do
cd "$VALDIR"

* ==================== Checks on what the text says =================
foreach m in m1 m2 m3 {
    estimates restore `m'
    local t = _b[ins_none_before]/_se[ins_none_before]
    assert 2*ttail(e(df_r), abs(`t')) > 0.10
}
estimates restore m3
assert _b[smoke_before] > 0 & _b[ins_medicaid_before] < 0
local f : dir "prams_p/output_2022" files "fig*.png"
local n : word count `f'
assert `n' == 7
confirm file "prams_p/output_2022/prams22_master.csv"

display as result "VALIDATION PASSED: 60_ap_04__claim1"
