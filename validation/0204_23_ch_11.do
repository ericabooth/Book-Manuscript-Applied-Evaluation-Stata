* ----------------------------------------------------------------------------
* Validation script 0204: 23_ch_11
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 298 (Chapter 5)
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


* -- setup for this block
clear
set seed 20260704
set obs 400
gen latent = rnormal(0,1)
forvalues i = 1/4 {
    gen q`i' = max(1, min(5, round(3.4 + .9*latent + rnormal(0,.7))))
}
* q5 is reverse-worded on the form
gen q5 = max(1, min(5, round(3.6 - .9*latent + rnormal(0,.7))))
gen duration_sec = round(rgamma(9, 34))
* plant 12 straight-liners: all 4s on the raw form, fast finishes
replace q1=4 if _n<=12
replace q2=4 if _n<=12
replace q3=4 if _n<=12
replace q4=4 if _n<=12
replace q5=4 if _n<=12
replace duration_sec = round(rgamma(3, 16)) if _n<=12

* ==================== The block as printed =========================
egen rowsd_raw = rowsd(q1 q2 q3 q4 q5)  // raw form, before reverse-coding
gen byte flag = rowsd_raw==0 | duration_sec < 90
count if flag

* ==================== Checks on what the text says =================
assert _N == 400
count if rowsd_raw == 0
assert r(N) == 14
count if rowsd_raw == 0 & _n > 12
assert r(N) == 2
count if flag
assert r(N) == 16
count if duration_sec < 90 & _n <= 12
assert r(N) == 12
count if duration_sec < 90 & _n > 12
assert r(N) == 2
count if duration_sec < 90 & rowsd_raw == 0 & _n > 12
assert r(N) == 0
summarize duration_sec if _n <= 12, detail
assert r(p50) == 54.5
summarize duration_sec if _n > 12, detail
assert r(p50) == 293.5
preserve
gen q5r = 6 - q5
egen scale = rowmean(q1 q2 q3 q4 q5r)
summarize scale, meanonly
assert abs(r(mean) - (3.17)) <= .005
summarize scale if !flag, meanonly
assert abs(r(mean) - (3.16)) <= .005
restore

display as result "VALIDATION PASSED: 23_ch_11"
