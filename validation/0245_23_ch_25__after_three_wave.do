* ----------------------------------------------------------------------------
* Validation script 0245: 23_ch_25__after_three_wave
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 628 (Chapter 5)
* Variant: text: the codebook gets its own name, so it does not replace the
* three-wave workbook of the figure (its Changes sheet keeps six rows)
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

* -- earlier block 23_ch_24 (23_ch05.tex:602)
do "$BOOKROOT/code/ch05_demo_inputs.do"
local w "staff_survey_w1.dta staff_survey_w2.dta staff_survey_w3.dta"
datadictionary, files("`w'") wavenames("2019 2021 2023")      ///
    excel(staff_codebook) saving(staff_codebook) replace
return list

* -- setup for this block
do "$BOOKROOT/code/ch05_demo_inputs.do"

* ==================== The block as printed =========================
use staff, clear
datadictionary, excel(staff_extract_codebook) ///
    dofile(staff_relabel) replace
export delimited using staff.csv, nolabel replace

* ==================== Checks on what the text says =================
confirm file "staff_extract_codebook.xlsx"
import excel using "staff_codebook.xlsx", sheet("Changes") firstrow clear allstring
assert _N == 6

display as result "VALIDATION PASSED: 23_ch_25__after_three_wave"
