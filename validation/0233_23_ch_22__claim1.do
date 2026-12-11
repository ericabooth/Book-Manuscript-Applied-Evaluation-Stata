* ----------------------------------------------------------------------------
* Validation script 0233: 23_ch_22__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 583 (Chapter 5)
* Claim: text: ch05_demo_inputs.do repeats the package test file's data step
* (same two workbooks)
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
capture mkdir tb
global cxtest "tb"
clear
set obs 12
gen str8 concept_id = "c" + string(_n, "%02.0f")
expand 3
bysort concept_id: gen wave = _n
gen str80 q_text = "Wording for " + concept_id + " (baseline)"
* one wording change in wave 2, persisting into wave 3: c05
replace q_text = "Wording for c05, revised in wave 2" ///
    if concept_id == "c05" & wave >= 2
* one item added in wave 2: c12 was not fielded in wave 1
drop if concept_id == "c12" & wave == 1
* one item dropped in wave 3: c09
drop if concept_id == "c09" & wave == 3
gen str40 options = "1 Yes/2 No"
replace options = "1 Yes/2 No/3 Not sure" if concept_id == "c03" & wave >= 2
gen str8 study = cond(real(substr(concept_id, 2, .)) <= 6, "core", "module")
assert _N == 34
export excel using "$cxtest/crosswalk_w3.xlsx", firstrow(variables) replace
export delimited using "$cxtest/crosswalk_w3.csv", replace

* prior vintage: identical except c05's wave-2 rewording is not yet recorded
preserve
replace q_text = "Wording for c05 (baseline)" if concept_id == "c05" & wave == 2
export excel using "$cxtest/crosswalk_prior.xlsx", firstrow(variables) replace
restore

* ==================== The block as printed =========================
foreach f in crosswalk_w3 crosswalk_prior {
    import excel using "tb/`f'.xlsx", firstrow clear allstring
    tempfile t
    save "`t'"
    import excel using "`f'.xlsx", firstrow clear allstring
    cf _all using "`t'", all
}

display as result "VALIDATION PASSED: 23_ch_22__claim1"
