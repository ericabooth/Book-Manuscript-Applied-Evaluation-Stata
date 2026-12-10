* ----------------------------------------------------------------------------
* Validation script 0402: 32_ch_03__as_read_same
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 137 (Chapter 8)
* Variant: text: 'the panel comes out the same whatever ran before'; run right
* after the Oaxaca block, the panel matches a fresh session's signature and
* checks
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
* -- earlier block 32_ch_02 (32_ch08.tex:58)
sysuse nlsw88, clear
keep if inlist(race, 1, 2)      // White vs. Black
gen white  = race == 1
gen lnwage = ln(wage)
oaxaca lnwage grade ttl_exp tenure hours union, ///
    by(white) pooled detail

* ==================== The block as printed =========================
clear
set seed 20260704
set obs 60
gen unit = _n
gen cohort = cond(unit<=20, 5, cond(unit<=40, 9, 0))
gen unit_fe = rnormal(0, 2)
expand 12
bysort unit: gen period = _n
sort period unit
by period: gen double time_fe = rnormal(0, 1) if _n == 1
by period: replace time_fe = time_fe[1]
sort unit period
gen exposure = cond(cohort==0, ., period - cohort)
gen treated  = cohort>0 & period>=cohort
gen effect   = cond(treated, 2 + exposure, 0)
gen y = 5 + unit_fe + time_fe + effect + rnormal(0, 1)

* ==================== Checks on what the text says =================
datasignature
assert "`r(datasignature)'" == "720:9(107161):872009014:1995794174"
assert _N == 720
quietly summarize effect if treated
assert abs(r(mean) - 4.83) < 0.005
quietly summarize effect if treated & cohort == 5
assert abs(r(mean) - 5.5) < 1e-9
quietly summarize effect if treated & cohort == 9
assert abs(r(mean) - 3.5) < 1e-9
quietly count if treated & cohort == 5
local n5 = r(N)
quietly count if treated
assert abs(`n5'/r(N) - 2/3) < 1e-9
assert effect == 2 if exposure == 0
assert effect == 6 if exposure == 4
assert effect == 7 if exposure == 5
quietly summarize effect if cohort == 5
assert r(max) == 9
quietly summarize effect if cohort == 9
assert r(max) == 5

display as result "VALIDATION PASSED: 32_ch_03__as_read_same"
