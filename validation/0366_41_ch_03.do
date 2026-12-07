* ----------------------------------------------------------------------------
* Validation script 0366: 41_ch_03
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 128 (Chapter 9)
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

* Packages this block uses, installed into the empty folder above
ssc install statplot, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}
* -- earlier block 41_ch_02 (41_ch09.tex:105)
sysuse nlsw88, clear
statplot union married never_married collgrad ///
    south smsa c_city, ///
    percent sort descending wrap(12) ///
    ytitle("percent of respondents")
graph export "$figures/ch09_statplot2.png", ///
    replace width(2400)

* ==================== The block as printed =========================
statplot married never_married south smsa c_city ///
    union collgrad, percent wrap(12) ///
    headings(married = "{bf:Family}" ///
             south = "{bf:Location}" ///
             union = "{bf:Work and education}") ///
    xtitle("percent of respondents") frame(snapshot)

* ==================== Checks on what the text says =================
frame snapshot: describe
frame snapshot: assert _N == 7
graph describe Graph

display as result "VALIDATION PASSED: 41_ch_03"
