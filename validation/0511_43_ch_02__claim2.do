* ----------------------------------------------------------------------------
* Validation script 0511: 43_ch_02__claim2
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 75 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): text: fragment writes only the rows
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
* -- earlier block 43_ch_01 (43_ch11.tex:64)
if "$root" == "" global root "`c(pwd)'"
if "$clean" == "" global clean "$root/clean"
if "$output" == "" global output "$root/output"
capture mkdir "$clean"
capture mkdir "$output"
* Globals keep their values for the whole Stata session, so show the
* folders in use: if one points at an older copy of the project, reset it.
display as text "ch11_tables.do: folders in use: root=$root clean=$clean output=$output"

version 16                     // written for Stata 16 or newer
clear all
set more off
set linesize 90

*--- (a) Simulate a workforce program's participant earnings ------------------*
* 900 participants across three enrollment cohorts. Post-program quarterly
* earnings rise with a training-hours dose and with prior work experience.
set seed 20260704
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

save "$clean/ch11_earnings.dta", replace
eststo clear
eststo m1: regress earn hours
eststo m2: regress earn hours exper female i.cohort
* -- earlier block 43_ch_02 (43_ch11.tex:75)
esttab m1 m2 using "$output/ch11_wage_body.tex", ///
    replace fragment label collabels(none)      ///
    nonotes nostar nobaselevels                 ///
    b(%9.1f) se(%9.1f)                          ///
    stats(N r2, fmt(%9.0fc %9.3f)                ///
        labels("Participants" "R-squared"))      ///
    order(hours exper female)                    ///
    varlabels(_cons Constant)                    ///
    mtitle("Dose only" "Dose + controls")

* ==================== The block as printed =========================
esttab m1 m2 using "$output/ch11_wage_full.tex", replace ///
    label collabels(none) nonotes nostar nobaselevels ///
    b(%9.1f) se(%9.1f) stats(N r2, fmt(%9.0fc %9.3f) ///
        labels("Participants" "R-squared")) ///
    order(hours exper female) varlabels(_cons Constant) ///
    mtitle("Dose only" "Dose + controls")

* ==================== Checks on what the text says =================
assert strpos(fileread("$output/ch11_wage_body.tex"), "\begin{tabular}") == 0
assert strpos(fileread("$output/ch11_wage_full.tex"), "\begin{tabular}") > 0

display as result "VALIDATION PASSED: 43_ch_02__claim2"
