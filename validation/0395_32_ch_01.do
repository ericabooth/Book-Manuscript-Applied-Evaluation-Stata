* ----------------------------------------------------------------------------
* Validation script 0395: 32_ch_01
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 25 (Chapter 8)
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

* ==================== The block as printed =========================
clear
set seed 20260704
set obs 5000
gen true  = rnormal(0, 1)
gen formA = true + rnormal(0, sqrt(1/.85 - 1))
gen formB = true + rnormal(0, sqrt(1/.85 - 1))
_pctile formA, p(60)
scalar cut = r(r1)
gen byte profA = formA >= cut
gen byte profB = formB >= cut
count if profA != profB       // 876 of 5,000

* ==================== Checks on what the text says =================
assert r(N) == 876
assert abs(100*876/5000 - 17.5) < 0.05
quietly correlate formA formB
assert abs(r(rho) - 0.85) < 0.005
gen dist = abs(formA - cut)
gen byte flip = profA != profB
quietly summarize flip if dist < .5
assert abs(100*r(mean) - 37) < 0.5
quietly summarize flip if dist >= 1.5
assert abs(100*r(mean) - 0.2) < 0.05

display as result "VALIDATION PASSED: 32_ch_01"
