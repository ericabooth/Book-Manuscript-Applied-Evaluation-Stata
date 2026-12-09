* ----------------------------------------------------------------------------
* Validation script 0574: 53_ch_03__claim3
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 112 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L125 margin): "Reach for the
* precision(hex) option when you want the bits shown explicitly, as %21x".
* Validated 19.5.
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
ssc install writeinput, replace

* ==================== The block as printed =========================
clear
set obs 6
gen double d = .
replace d = 0.1 in 1
replace d = _pi in 2
replace d = 1/3 in 3
replace d = 1e-300 in 4
replace d = -123456789.123456789 in 5
replace d = 2^53 in 6
gen float f = .
replace f = 0.1 in 1
replace f = 1/3 in 2
replace f = 16777215 in 3
replace f = 1.17549435e-38 in 4
replace f = -3.4e38 in 5
replace f = 0.7 in 6
gen long l = 2147483620 - _n
gen int i = -32000 + _n
gen byte b = 100 - _n
format d f %9.2f
save wi_orig.dta, replace
writeinput d f l i b using wi_hex.do, replace precision(hex)
do wi_hex.do

* ==================== Checks on what the text says =================
cf _all using wi_orig.dta, all
mata: st_numscalar("hx", any(strpos(cat("wi_hex.do"), "X+001") :> 0))
assert hx == 1

display as result "VALIDATION PASSED: 53_ch_03__claim3"
