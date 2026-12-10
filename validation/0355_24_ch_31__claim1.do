* ----------------------------------------------------------------------------
* Validation script 0355: 24_ch_31__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 844 (Chapter 6)
* Claim: margin: the link variable is saved with the data and frlink rebuild
* restores the link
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
save women_linked, replace
use women_linked, clear
frlink rebuild indlevel

* ==================== Checks on what the text says =================
frget ind_wage2 = ind_wage, from(indlevel)
assert ind_wage2 == ind_wage

display as result "VALIDATION PASSED: 24_ch_31__claim1"
