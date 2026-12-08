* ----------------------------------------------------------------------------
* Validation script 0006: 11_ch_03
* Book: LaTeXBookCode/src/chapters/11_ch01.tex, line 254 (Chapter 1)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
global figures "$VALDIR/figures"
capture mkdir "$figures"

* ==================== The block as printed =========================
local url "https://data.bls.gov/cew/data/api"
import delimited "`url'/2023/1/area/48453.csv", ///
    clear varnames(1) stringcols(1 3)
keep if own_code == 5 & industry_code == "10"
list area_fips avg_wkly_wage, clean noobs abbreviate(13)

* ==================== Checks on what the text says =================
preserve
capture noisily {
assert _N == 1 & area_fips == "48453"
* prose claim (audit 2026-12-05): Text: "the keep line narrows them to one row" (net)
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 11_ch_03"
