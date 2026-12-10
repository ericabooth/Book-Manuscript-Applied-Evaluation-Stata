* ----------------------------------------------------------------------------
* Validation script 0339: 24_ch_25__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 592 (Chapter 6)
* Claim: box: the error 'variable region not constant within site' that
* widening region avoids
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

* -- setup for this block
clear
input int site int year served str5 region
101 2021 120 "N"
101 2022 145 "S"
102 2021 90 "E"
102 2022 110 "E"
end
capture log close rhreg
log using "rhreg.log", text replace name(rhreg)

* ==================== The block as printed =========================
* The text says this block stops with r(9).
capture noisily {
reshape wide served, i(site) j(year)
}
assert _rc == 9
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
capture log close rhreg
mata: _ll = cat("rhreg.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"variable region not constant within site"') > 0))
assert `_ok0'

display as result "VALIDATION PASSED: 24_ch_25__claim1"
