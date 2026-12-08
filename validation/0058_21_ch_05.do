* ----------------------------------------------------------------------------
* Validation script 0058: 21_ch_05
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 141 (Chapter 3)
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

* Packages this block uses, installed into the empty folder above
ssc install educationdata, replace
ssc install libjson, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
if c(os) != "Windows" {
    capture mkdir "~/.local"
    capture mkdir "~/.local/share"
}
global figures "$VALDIR/figures"
capture mkdir "$figures"
local _ck : env CENSUSKEY
if `"$censuskey"' == "" global censuskey `"`_ck'"'
global API_TOKEN "test_token_123"
* -- earlier block 21_ch_03 (21_ch03.tex:101)
educationdata using "district ccd enrollment", ///
    sub(year=2015:2022 grade=99 fips=48) clear
assert grade == 99
drop if missing(enrollment) | enrollment < 0
collapse (sum) enrollment (count) n_dist=enrollment, ///
    by(year) fast
format enrollment %12.0fc
list year enrollment n_dist, clean noobs abbreviate(10)

* ==================== The block as printed =========================
gen enroll_m = enrollment/1e6
local src "Source: Urban Institute Education Data Portal (CCD)."
local src "`src' Year is the fall of the school year."
twoway connected enroll_m year, ///
    lcolor(navy) mcolor(navy) msize(medsmall) ///
    xline(2020, lpattern(dash) lcolor(gs9)) ///
    text(5.54 2019.93 "COVID-19", place(w) ///
        size(small) color(gs6)) ///
    xlabel(2015(1)2022, labsize(small)) ///
    ylabel(5.3(0.05)5.55, angle(0) labsize(small) ///
        format(%4.2f)) ///
    xtitle("School year (fall)", size(small)) ///
    ytitle("Students enrolled (millions)", size(small)) ///
    title("Texas public school enrollment, 2015-2022", ///
        size(medium)) ///
    note("`src'", size(vsmall)) ///
    graphregion(margin(l=2 r=6)) ysize(4) xsize(5.4)
graph export "$figures/ch03_ccd_enrollment.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch03_ccd_enrollment.png"

display as result "VALIDATION PASSED: 21_ch_05"
