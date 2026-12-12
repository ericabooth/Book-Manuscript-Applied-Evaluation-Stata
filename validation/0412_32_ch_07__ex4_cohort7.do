* ----------------------------------------------------------------------------
* Validation script 0412: 32_ch_07__ex4_cohort7
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 199 (Chapter 8)
* Variant: exercise 4: a never-treated cohort coded 7 moves the aggregate away
* from 4.83, and csdid prints a warning that no never-treated group is
* available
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
* -- earlier block 32_ch_03 (32_ch08.tex:137)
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

* -- setup for this block
replace cohort = 7 if cohort == 0

* ==================== The block as printed =========================
csdid y, ivar(unit) time(period) gvar(cohort) method(dr) ///
    nevertreated base_period(varying) analytical pointwise
estat simple

* ==================== Checks on what the text says =================
matrix T = r(table)
matrix list T
assert abs(T[1,1] - 4.83) > abs(4.61741 - 4.83)
tempfile wlog
log using "`wlog'", text name(wchk) replace
csdid y, ivar(unit) time(period) gvar(cohort) method(dr) nevertreated base_period(varying) analytical pointwise
log close wchk
mata: st_local("hit", strofreal(sum(strpos(cat(st_local("wlog")), "warning: No never-treated group available") :> 0)))
assert `hit' >= 1

display as result "VALIDATION PASSED: 32_ch_07__ex4_cohort7"
