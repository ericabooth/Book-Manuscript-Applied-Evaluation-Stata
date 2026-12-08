* ----------------------------------------------------------------------------
* Validation script 0151: 23_ch_13__claim2
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 377 (Chapter 5)
* Claim: text: in Stata 18 and later, the official svycal rake command also
* rakes weights to known population totals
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
if c(stata_version) < 18 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: svycal rake is in Stata 18 and later"
    exit
}

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* -- setup for this block
clear
set seed 20260704
set obs 2000
gen byte region = 1 + (runiform() > 0.5)
gen byte young  = runiform() < 0.4
gen byte resp   = runiform() < (0.55 - 0.25*young + 0.10*(region==2))
label define reg 1 "North" 2 "South"
label values region reg
adopath ++ "$BOOKROOT/code/nonresponse"

* ==================== The block as printed =========================
count if region == 2
local s = r(N)
count if young == 1
local y = r(N)
gen byte one = 1
svycal rake i.region i.young if resp [pw = one], generate(w1) ///
    totals(2.region = `s' 1.young = `y' _cons = 2000)

* ==================== Checks on what the text says =================
summarize young if resp [aw = w1], meanonly
local wy = r(mean)
summarize young, meanonly
assert abs(`wy' - r(mean)) < .001
* the same weights as nonresponse's, up to scale (range 0.72 to 1.77)
summarize w1, meanonly
assert abs(r(min)/r(mean) - .72) <= .005 & abs(r(max)/r(mean) - 1.77) <= .005

display as result "VALIDATION PASSED: 23_ch_13__claim2"
