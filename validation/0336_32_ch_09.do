* ----------------------------------------------------------------------------
* Validation script 0336: 32_ch_09
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 241 (Chapter 8)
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
ssc install csdid, replace
ssc install drdid, replace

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
* -- earlier block 32_ch_03 (32_ch08.tex:130)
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

* ==================== The block as printed =========================
csdid y, ivar(unit) time(period) gvar(cohort) method(dr) ///
    nevertreated base_period(varying) analytical pointwise
estat event
csdid_plot

* ==================== Checks on what the text says =================
graph describe Graph
assert abs(e(wald_pvalue) - 0.04) < 0.005
quietly estat event
matrix E = r(table)
forvalues j = 1/7 {
    assert E[5,`j'] < 0 & E[6,`j'] > 0
}
assert abs(E[1,colnumb(E,"Tp0")] - 1.8) < 0.05
assert E[1,colnumb(E,"Tp5")] > 6 & E[1,colnumb(E,"Tp4")] < 6
assert abs(E[1,colnumb(E,"Tp7")] - 8.6) < 0.05
assert abs((E[1,colnumb(E,"Tp7")] - E[1,colnumb(E,"Tp0")])/7 - 1) < 0.1
assert abs(E[1,colnumb(E,"Post_avg")] - 5) < 0.5

display as result "VALIDATION PASSED: 32_ch_09"
