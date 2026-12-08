* ----------------------------------------------------------------------------
* Validation script 0319: 32_ch_06
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 178 (Chapter 8)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'xtdidregress (Stata~17 and later) fits the same regression, and estat bdecomp (Stata~18 and later) splits its estimate ... The block below need"
    exit
}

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
xtset unit period
xtdidregress (y) (treated), group(unit) time(period)
estat bdecomp

* ==================== Checks on what the text says =================
matrix BD = r(atet_comp_b)
matrix BW = r(atet_comp_w)
matrix list BD
matrix list BW
assert abs(BD[1,1] - 4.29) < 0.005 & abs(BW[1,1] - 2/3) < 0.0001
assert abs(BD[1,2] - 3.52) < 0.005 & abs(BW[1,2] - 1/6) < 0.0001
assert abs(BD[1,3] + 0.24) < 0.005 & abs(BW[1,3] - 1/6) < 0.0001
matrix E = e(b)
assert abs(E[1,1] - 3.40) < 0.005
assert reldif(BW[1,1]*BD[1,1] + BW[1,2]*BD[1,2] + BW[1,3]*BD[1,3], E[1,1]) < 1e-6
return list

display as result "VALIDATION PASSED: 32_ch_06"
