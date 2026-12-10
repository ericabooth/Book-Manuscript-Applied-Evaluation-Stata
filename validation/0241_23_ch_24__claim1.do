* ----------------------------------------------------------------------------
* Validation script 0241: 23_ch_24__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 611 (Chapter 5)
* Claim: text: on a stitched panel, wave(wave) still writes a per-wave row
* with per-wave missingness, a variable absent from a wave reads as 100
* percent missing, and changed is left blank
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
use staff_survey_w1.dta, clear
gen int wave = 2019
append using staff_survey_w2.dta
replace wave = 2021 if missing(wave)
append using staff_survey_w3.dta
replace wave = 2023 if missing(wave)
datadictionary, wave(wave) excel(panel_codebook) saving(panel_codebook) replace
use panel_codebook.dta, clear
list name wave n pctmiss changed if inlist(name, "q4", "q7", "hours"), clean noobs

* ==================== Checks on what the text says =================
confirm variable changed
count if changed != ""
assert r(N) == 0
assert pctmiss == 100 if name == "q4" & wave == "2021"
assert pctmiss == 100 if name == "q7" & inlist(wave, "2019", "2021")
assert abs(pctmiss - 15.2) <= .05 if name == "hours" & wave == "2021"
assert n == 210 if name == "id" & wave == "2021"

display as result "VALIDATION PASSED: 23_ch_24__claim1"
