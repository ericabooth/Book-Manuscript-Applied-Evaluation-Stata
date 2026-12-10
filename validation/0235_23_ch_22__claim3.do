* ----------------------------------------------------------------------------
* Validation script 0235: 23_ch_22__claim3
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 573 (Chapter 5)
* Claim: text: an item that skips a wave and returns reworded counts as
* removed then added, not reworded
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* ==================== The block as printed =========================
clear
set obs 3
gen str4 concept_id = "c01"
gen wave = _n
gen str40 q_text = cond(wave == 3, "Reworded on return", "Original wording")
drop if wave == 2
set obs 5
replace concept_id = "c02" in 3/5
replace wave = _n - 2 in 3/5
replace q_text = "Stable item" in 3/5
export excel using "skipback.xlsx", firstrow(variables) replace
cxchangelog using skipback.xlsx, wave(wave) concept(concept_id) wording(q_text) out(codebook_skip) replace

* ==================== Checks on what the text says =================
assert r(n_changes) == 0
assert r(n_removed) >= 1 & r(n_added) >= 1

display as result "VALIDATION PASSED: 23_ch_22__claim3"
