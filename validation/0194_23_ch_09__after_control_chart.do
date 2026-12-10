* ----------------------------------------------------------------------------
* Validation script 0194: 23_ch_09__after_control_chart
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 220 (Chapter 5)
* Variant: the block's clear makes it independent of the 48-row control-chart
* data left in memory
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

* -- earlier block 23_ch_04 (23_ch05.tex:74)
clear
set seed 20260704
set obs 48
egen site = seq(), block(6)      // 8 sites
bysort site: gen week = _n       // 6 weeks each
gen rate = 70 + rnormal(0, 6)    // target 70%
replace rate = rate - 14 if inlist(site,3,6) & week>=4
replace rate = min(max(rate,0),100)
* -- earlier block 23_ch_05 (23_ch05.tex:90)
summarize rate
local cl = 70
local sd = r(sd)
local lcl = `cl' - 2*`sd'
local ucl = `cl' + 2*`sd'
gen byte alarm = rate < `lcl'

* ==================== The block as printed =========================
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

* ==================== Checks on what the text says =================
assert _N == 320
assert abs(r(alpha) - .907) < .0005
* Table: top-two-box percent agree by site and the scale mean
preserve
forvalues i = 1/5 {
    gen agree`i' = 100*(q`i' >= 4)
}
egen smean = rowmean(q1 q2 q3 q4 q5)
foreach v of varlist agree1-agree5 smean {
    summarize `v', meanonly
    local all_`v' = r(mean)
}
assert abs(`all_agree1' - (48.8)) <= .05 & abs(`all_agree2' - (46.6)) <= .05 & abs(`all_agree3' - (57.5)) <= .05
assert abs(`all_agree4' - (34.7)) <= .05 & abs(`all_agree5' - (46.6)) <= .05 & abs(`all_smean' - (3.30)) <= .005
collapse (mean) agree1-agree5 smean, by(site)
matrix T = (70.0,65.0,77.5,55.0,62.5,3.94 \ 57.5,50.0,60.0,37.5,52.5,3.54 \ 7.5,17.5,22.5,12.5,12.5,2.25 \ 65.0,60.0,72.5,37.5,65.0,3.71 \ 65.0,57.5,75.0,42.5,55.0,3.72 \ 5.0,5.0,10.0,7.5,7.5,2.02 \ 67.5,65.0,82.5,47.5,70.0,3.85 \ 52.5,52.5,60.0,37.5,47.5,3.39)
forvalues s = 1/8 {
    forvalues j = 1/5 {
        assert abs(agree`j'[`s'] - (T[`s', `j'])) <= .05
    }
    assert abs(smean[`s'] - T[`s', 6]) <= .005
    * Q3 highest at every site
    assert agree3[`s'] >= max(agree1[`s'], agree2[`s'], agree4[`s'], agree5[`s'])
}
* Q4 lowest at six of the eight sites
gen byte q4low = agree4 <= min(agree1, agree2, agree3, agree5)
count if q4low
assert r(N) == 6
restore

display as result "VALIDATION PASSED: 23_ch_09__after_control_chart"
