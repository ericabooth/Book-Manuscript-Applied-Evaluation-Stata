* ----------------------------------------------------------------------------
* Validation script 0201: 23_ch_10__claim3
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 242 (Chapter 5)
* Claim: text: alpha reverses a negatively correlated item, the index averages
* it as coded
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

* -- earlier block 23_ch_09 (23_ch05.tex:220)
clear
set seed 20260704
set obs 320                        // 40 respondents x 8 sites
egen site = seq(), block(40)
gen siteq = 0.55
replace siteq = -0.75 if inlist(site,3,6)   // sites 3 and 6 run low
gen respq = siteq + rnormal(0,0.7)
forvalues i = 1/5 {
    local d = 0
    if `i'==3 local d =  0.35
    if `i'==4 local d = -0.35
    gen double z`i' = respq + `d' + rnormal(0,0.6)
    gen byte q`i' = 1 + (z`i'>-1.1) + (z`i'>-0.4) ///
                      + (z`i'>0.3) + (z`i'>1.0)
}
alpha q1 q2 q3 q4 q5

* -- setup for this block
adopath ++ "$BOOKROOT/code/likertscale"

* ==================== The block as printed =========================
gen q5x = 6 - q5   // a forgotten reversal
likertscale q1 q2 q3 q4 q5x, agree(4 5) genstub(lr_) index(lr_index)

* ==================== Checks on what the text says =================
assert abs(r(alpha) - .907) < .0005
egen chk = rowmean(q1 q2 q3 q4 q5x)
assert lr_index == chk
summarize lr_index, meanonly
assert abs(r(mean) - 3.30) > .05

display as result "VALIDATION PASSED: 23_ch_10__claim3"
