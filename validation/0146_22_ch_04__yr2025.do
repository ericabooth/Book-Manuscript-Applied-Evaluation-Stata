* ----------------------------------------------------------------------------
* Validation script 0146: 22_ch_04__yr2025
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 111 (Chapter 4)
* Variant: text: swap 2024 for 2025 in the yr macro and the script rebuilds
* the final annual vintage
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
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* ==================== The block as printed =========================
local yr   2025
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data`yr'.csv" ///
     "$raw/chr`yr'.csv", replace
import delimited "$raw/chr`yr'.csv", clear varnames(1)

* ==================== Checks on what the text says =================
confirm file "$raw/chr2025.csv"
assert _N > 3000
confirm variable prematuredeathrawvalue childreninpovertyrawvalue

display as result "VALIDATION PASSED: 22_ch_04__yr2025"
