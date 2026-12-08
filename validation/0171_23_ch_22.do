* ----------------------------------------------------------------------------
* Validation script 0171: 23_ch_22
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 573 (Chapter 5)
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace force
ssc install datadictionary, replace
ssc install srctag, replace
ssc install surveymap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* -- setup for this block
do "$BOOKROOT/code/ch05_demo_inputs.do"

* ==================== The block as printed =========================
cxchangelog using crosswalk_w3.xlsx, wave(wave)  ///
    concept(concept_id) wording(q_text)          ///
    options(options) study(study) summary        ///
    compare(crosswalk_prior.xlsx)                ///
    out(codebook_w3) replace
return list

* ==================== Checks on what the text says =================
assert r(n_concepts) == 12 & r(n_waves) == 3
assert r(n_added) == 1 & r(n_removed) == 1 & r(n_changes) == 1
assert r(n_diff) == 1
confirm file "codebook_w3.xlsx"
import excel using "codebook_w3.xlsx", describe
local sheets ""
forvalues i = 1/`r(N_worksheet)' {
    local sheets "`sheets' `r(worksheet_`i')'"
}
display "`sheets'"
assert strpos("`sheets'", "items_by_wave") & strpos("`sheets'", "options_by_wave") & strpos("`sheets'", "wave_summary")

display as result "VALIDATION PASSED: 23_ch_22"
