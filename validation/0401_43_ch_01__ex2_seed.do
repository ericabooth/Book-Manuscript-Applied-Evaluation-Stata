* ----------------------------------------------------------------------------
* Validation script 0401: 43_ch_01__ex2_seed
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 64 (Chapter 11)
* Variant: Exercise 2: another seed gives different coefficients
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
ssc install estout, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global output "$VALDIR/output"
capture mkdir "$output"

* -- setup for this block
set seed 12345
set obs 900
gen id       = _n
gen cohort   = 1 + mod(_n, 3)            // cohorts 1, 2, 3 (roughly equal)
label define coh 1 "2022 cohort" 2 "2023 cohort" 3 "2024 cohort"
label values cohort coh

gen female   = runiform() < 0.54
gen exper    = max(0, round(rnormal(6, 4)))      // years of prior work
gen hours    = round(20 + 60*runiform())         // training hours 20-80

* True data-generating process (dollars per quarter):
gen earn = 3800 + 22*hours + 140*exper - 260*female ///
           + 300*(cohort==2) + 640*(cohort==3) + rnormal(0, 900)
replace earn = round(earn)
label var earn   "Quarterly earnings ($)"
label var hours  "Training hours"
label var exper  "Prior experience (yrs)"
label var female "Female"

* ==================== The block as printed =========================
eststo clear
eststo m1: regress earn hours
eststo m2: regress earn hours exper female i.cohort

* ==================== Checks on what the text says =================
assert e(N) == 900
estimates restore m2
assert abs(_b[hours] - 20.012522) > 1e-3

display as result "VALIDATION PASSED: 43_ch_01__ex2_seed"
