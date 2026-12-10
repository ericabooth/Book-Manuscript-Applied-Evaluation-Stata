* ----------------------------------------------------------------------------
* Validation script 0275: 24_ch_09__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 245 (Chapter 6)
* Claim: text: mergemap demo writes three small do-files, scans them, and
* shows the output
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
ssc install mergemap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
mergemap demo

* ==================== Checks on what the text says =================
local nev = r(N_events)
local f : dir "mergemap_demo" files "*.do"
assert `: word count `f'' == 3
assert `nev' > 0 & !missing(`nev')
mata: _d = dir("mergemap_demo", "files", "*.do"); _s = ""; for (_i = 1; _i <= rows(_d); _i++) _s = _s + " " + invtokens(cat("mergemap_demo/" + _d[_i])', " "); st_local("ok", strofreal(strpos(_s, "sysuse auto") > 0 & strpos(_s, "sysuse census") > 0))
assert `ok'

display as result "VALIDATION PASSED: 24_ch_09__claim1"
