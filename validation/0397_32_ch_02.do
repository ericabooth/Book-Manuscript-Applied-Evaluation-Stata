* ----------------------------------------------------------------------------
* Validation script 0397: 32_ch_02
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 58 (Chapter 8)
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
ssc install oaxaca, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse nlsw88, clear
keep if inlist(race, 1, 2)      // White vs. Black
gen white  = race == 1
gen lnwage = ln(wage)
oaxaca lnwage grade ttl_exp tenure hours union, ///
    by(white) pooled detail

* ==================== Checks on what the text says =================
assert e(N) == 1841
count if e(sample) & white == 1
assert r(N) == 1345
count if e(sample) & white == 0
assert r(N) == 496
matrix b = e(b)
assert abs(b[1,"overall:difference"] + 0.16) < 0.005
assert abs(100*(exp(b[1,"overall:difference"]) - 1) + 15) < 0.5
assert abs(b[1,"overall:explained"] + 0.035) < 0.0005
assert abs(b[1,"overall:unexplained"] + 0.123) < 0.0005
assert abs(b[1,"overall:explained"]/b[1,"overall:difference"] - 0.2) < 0.03
assert abs(b[1,"explained:grade"] + 0.068) < 0.0005
assert abs(b[1,"explained:grade"]) > abs(b[1,"overall:explained"])
foreach v in ttl_exp tenure hours union {
    assert b[1,"explained:`v'"] > 0
}
local others = b[1,"explained:ttl_exp"] + b[1,"explained:tenure"] + b[1,"explained:hours"] + b[1,"explained:union"]
assert abs(`others'/abs(b[1,"explained:grade"]) - 0.5) < 0.1

display as result "VALIDATION PASSED: 32_ch_02"
