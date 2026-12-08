* ----------------------------------------------------------------------------
* Validation script 0270: 24_ch_31__claim2
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 844 (Chapter 6)
* Claim: text: 'in Stata 18 and later, fralias add makes them available
* without copying' (the frget bullet)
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
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: fralias add is in Stata 18 and later"
    exit
}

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

* -- setup for this block
frlink m:1 industry, frame(indlevel)
capture log close fralias
log using "fralias.log", text replace name(fralias)

* ==================== The block as printed =========================
fralias add ind_wage n_women, from(indlevel)

* ==================== Checks on what the text says =================
capture log close fralias
mata: _ll = cat("fralias.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"(2 variables aliased from linked frame)"') > 0))
assert `_ok0'
assert !missing(ind_wage) & !missing(n_women)
frame indlevel: assert _N == 12
frget w2 = ind_wage, from(indlevel)
assert w2 == ind_wage

display as result "VALIDATION PASSED: 24_ch_31__claim2"
