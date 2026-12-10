* ----------------------------------------------------------------------------
* Validation script 0357: 24_ch_32
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 852 (Chapter 6)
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
* -- earlier block 24_ch_29 (24_ch06.tex:814)
sysuse nlsw88, clear
keep idcode industry wage union
drop if missing(industry)          // 14 dropped, 2,232 women left

frame put industry wage, into(indlevel)
frame indlevel {
    collapse (mean) ind_wage = wage (count) n_women = wage, by(industry)
    format ind_wage %6.2f
    list in 1/4, noobs abbrev(12)
}
* -- earlier block 24_ch_31 (24_ch06.tex:844)
frlink m:1 industry, frame(indlevel)
frget ind_wage n_women, from(indlevel)

* ==================== The block as printed =========================
gen above = wage > ind_wage if !missing(wage, ind_wage)
label define ab 0 "at or below" 1 "above"
label values above ab
tabulate above

* ==================== Checks on what the text says =================
preserve
capture noisily {
frame indlevel: save "zz_indlevel.dta", replace
drop ind_wage n_women indlevel
merge m:1 industry using "zz_indlevel.dta", keepusing(ind_wage) assert(match) nogenerate
gen byte above_m = wage > ind_wage if !missing(wage, ind_wage)
assert above_m == above
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
count if above == 1
assert r(N) == 790
count if above == 0
assert r(N) == 1442
frame indlevel: assert _N == 12

display as result "VALIDATION PASSED: 24_ch_32"
