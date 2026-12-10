* ----------------------------------------------------------------------------
* Validation script 0361: 24_ch_36
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 952 (Chapter 6)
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
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_34 (24_ch06.tex:913)
webuse nlswork, clear
set seed 20260704
keep idcode year ln_wage hours tenure union wks_ue msp
sample 200, count
misstable patterns ln_wage hours ///
    tenure union wks_ue msp, frequency

* ==================== The block as printed =========================
local vars ln_wage hours tenure union wks_ue msp
tempname M
tempfile mm
postfile `M' str12 varname double pctmiss using "`mm'", replace
foreach v of local vars {
    quietly count if missing(`v')
    post `M' ("`v'") (100*r(N)/_N)
}
postclose `M'
use "`mm'", clear
graph hbar (mean) pctmiss, ///
    over(varname, sort(1) descending) ///
    bar(1, color(maroon)) ///
    blabel(bar, format(%3.0f)) ///
    ytitle("percent of 200 sampled rows missing")
graph export "ch06_missmap.png", replace width(2400)

* ==================== Checks on what the text says =================
confirm file "ch06_missmap.png"
assert _N == 6
assert pctmiss == 30 if varname == "union"
assert pctmiss == 23 if varname == "wks_ue"
assert pctmiss == 1 if inlist(varname, "hours", "tenure")
assert pctmiss == 0 if inlist(varname, "ln_wage", "msp")

display as result "VALIDATION PASSED: 24_ch_36"
