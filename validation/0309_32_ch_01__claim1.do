* ----------------------------------------------------------------------------
* Validation script 0309: 32_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 25 (Chapter 8)
* Claim: margin note: median split of wages R2 0.106 -> 0.158; on log wages
* the split costs 8.7 percent (code: ch08_did.do part (e))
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
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse nlsw88, clear
quietly regress wage grade
local r2_raw = e(r2)
quietly summarize wage, detail
gen byte above = wage > r(p50)
quietly regress above grade
local r2_split = e(r2)
gen lnwage = ln(wage)
quietly regress lnwage grade
local r2_log = e(r2)
di "R2 raw = " %5.3f `r2_raw' "  split = " %5.3f `r2_split' ///
   "  log = " %5.3f `r2_log' "  split cost vs log = " %4.1f 100*(1 - `r2_split'/`r2_log') "%"
* freeze: the margin note prints 0.106, 0.158, and 8.7 percent
if "`freeze'" != "0" {
    assert abs(`r2_raw' - 0.106) < 0.0005 & abs(`r2_split' - 0.158) < 0.0005
    assert abs(100*(1 - `r2_split'/`r2_log') - 8.7) < 0.05
}
di "MEDIANSPLIT_OK"

display as result "VALIDATION PASSED: 32_ch_01__claim1"
