* ----------------------------------------------------------------------------
* Validation script 0451: 32_ch_19__claim1
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 473 (Chapter 8)
* Claim: exercise 6: the options as listed (no reps()); r(p50) near the
* hand-coded 1.47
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
net install roisim, from("https://raw.githubusercontent.com/ericabooth/roisim-stata-public/main/") replace force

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
roisim, effect(3000) se(900) costlow(3800) costhigh(4600) discountrange(0.02 0.07) horizonrange(3 5) seed(20260706)

* ==================== Checks on what the text says =================
assert abs(r(p50) - 1.47) < 0.02
assert r(reps) == 10000

display as result "VALIDATION PASSED: 32_ch_19__claim1"
