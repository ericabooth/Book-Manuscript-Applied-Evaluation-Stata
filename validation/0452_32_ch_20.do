* ----------------------------------------------------------------------------
* Validation script 0452: 32_ch_20
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 516 (Chapter 8)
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
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* -- setup for this block
clear
set seed 20260807
set obs 3000

gen u = runiform()
gen byte grp = 1 + (u>.40) + (u>.65) + (u>.80) + (u>.90) + (u>.96)

gen byte treat = runiform() < .5
* true effect rises with grp: 2.0 + 0.9*grp  (grp1 2.9 ... grp6 7.4)
gen true_fx = 2.0 + 0.9*grp
gen y = 50 + true_fx*treat + 2*(grp==1) - 1*(grp==4) + rnormal(0, 10)

* the six estimates go to a temporary file, so nothing is written to code/
tempname h
tempfile subfx
postfile `h' grp n b se using "`subfx'", replace

* ==================== The block as printed =========================
forvalues g = 1/6 {
    quietly regress y treat if grp==`g'
    quietly count if grp==`g'
    post `h' (`g') (r(N)) (_b[treat]) (_se[treat])
}
postclose `h'
use "`subfx'", clear

* precision-weighted pooled effect, then empirical-Bayes shrinkage
gen double w  = 1/se^2
gen double wb = w*b
quietly summarize wb
local sumwb = r(sum)
quietly summarize w
local sumw = r(sum)
local B = `sumwb'/`sumw'
gen double q = w*(b - `B')^2
quietly summarize q
local Q = r(sum)
gen double w2 = w^2
quietly summarize w2
local tau2 = max(0, (`Q' - 5) / (`sumw' - r(sum)/`sumw'))
gen double rel   = `tau2'/(`tau2' + se^2)
gen double b_shr = rel*b + (1-rel)*`B'

* ==================== Checks on what the text says =================
preserve
capture noisily {
clear
set seed 20260807
set obs 3000

gen u = runiform()
gen byte grp = 1 + (u>.40) + (u>.65) + (u>.80) + (u>.90) + (u>.96)

gen byte treat = runiform() < .5
* true effect rises with grp: 2.0 + 0.9*grp  (grp1 2.9 ... grp6 7.4)
gen true_fx = 2.0 + 0.9*grp
collapse (mean) true_fx (count) nn = u, by(grp)
assert _N == 6
assert reldif(true_fx, 2 + 0.9*grp) < 1e-6
assert abs(true_fx[1] - 2.9) < 1e-6 & abs(true_fx[6] - 7.4) < 1e-6
assert abs(true_fx[5] - 6.5) < 1e-6
assert nn[1] == 1209 & nn[6] == 122
assert nn < nn[_n-1] if _n > 1
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
assert abs(`B' - 4.28) < 0.005
assert abs(`tau2' - 0.44) < 0.005
assert n[1] == 1209 & n[6] == 122
assert (b_shr - b)*(b_shr - `B') <= 1e-9
gen double truth = 2 + 0.9*grp
assert abs(truth[5] - 6.5) < 1e-9
count if abs(b_shr - truth) > abs(b - truth)
assert r(N) == 5
assert abs(b[5] - 7.63) < 0.005 & abs(rel[5] - 0.15) < 0.005 & abs(b_shr[5] - 4.78) < 0.005
assert abs(b[1] - 3.47) < 0.005 & abs(b_shr[1] - 3.81) < 0.005 & abs(rel[1] - 0.58) < 0.005
assert rel < rel[_n-1] & n < n[_n-1] if _n > 1
assert abs(truth[1] - 2.9) < 1e-9 & abs(truth[6] - 7.4) < 1e-9
drop truth

display as result "VALIDATION PASSED: 32_ch_20"
