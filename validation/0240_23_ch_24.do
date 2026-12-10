* ----------------------------------------------------------------------------
* Validation script 0240: 23_ch_24
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 611 (Chapter 5)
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
local w "staff_survey_w1.dta staff_survey_w2.dta staff_survey_w3.dta"
datadictionary, files("`w'") wavenames("2019 2021 2023")      ///
    excel(staff_codebook) saving(staff_codebook) replace
return list

* ==================== Checks on what the text says =================
assert "`r(xlsx)'" == "staff_codebook.xlsx" & "`r(dta)'" == "staff_codebook.dta"
_return hold _zz24
import excel using "staff_codebook.xlsx", describe
local sh ""
forvalues i = 1/`r(N_worksheet)' {
    local sh "`sh' `r(worksheet_`i')'"
}
local sh : list retokenize sh
assert "`sh'" == "Overview Variables ValueLabels Changes"
_return restore _zz24
assert r(nvars) == 25
assert r(nchanges) == 6
* straight from the wave files ch05_demo_inputs.do wrote: N and hours missing
preserve
local i = 0
foreach w in 180:7.8 210:15.2 195:9.2 {
    local ++i
    use staff_survey_w`i'.dta, clear
    gettoken n p : w, parse(":")
    local p : subinstr local p ":" ""
    assert _N == `n'
    count if missing(hours)
    assert abs(100*r(N)/_N - `p') <= .05
}
restore
confirm file "staff_codebook.xlsx"
confirm file "staff_codebook.dta"
preserve
use staff_codebook.dta, clear
* 180, 210, 195 responses; hours missing 7.8, 15.2, 9.2 percent
assert n == 180 if name == "id" & wave == "2019"
assert n == 210 if name == "id" & wave == "2021"
assert n == 195 if name == "id" & wave == "2023"
assert abs(pctmiss - 7.8) <= .05 if name == "hours" & wave == "2019"
assert abs(pctmiss - 15.2) <= .05 if name == "hours" & wave == "2021"
assert abs(pctmiss - 9.2) <= .05 if name == "hours" & wave == "2023"
* q2: four categories under agree4 in 2019, five under agree5 in 2023
assert distinct == 4 & vallab == "agree4" if name == "q2" & wave == "2019"
assert distinct == 5 & vallab == "agree5" if name == "q2" & wave == "2023"
* changed marks q1 (label) and q2 (categories) in 2023 and nothing else
assert changed == "label" if name == "q1" & wave == "2023"
assert changed == "categories" if name == "q2" & wave == "2023"
count if changed != ""
assert r(N) == 2
* the Changes sheet: the six rows r(nchanges) counts
import excel using "staff_codebook.xlsx", sheet("Changes") firstrow clear allstring
assert _N == 6
count if name == "q4" & change == "variable dropped" & wavepair == "2019 -> 2021"
assert r(N) == 1
count if name == "q6" & change == "variable added" & wavepair == "2019 -> 2021"
assert r(N) == 1
count if name == "q7" & change == "variable added" & wavepair == "2021 -> 2023"
assert r(N) == 1
count if name == "q1" & change == "variable label changed"
assert r(N) == 1
count if name == "q2" & change == "value label set changed"
assert r(N) == 1
count if name == "q2" & change == "display format changed"
assert r(N) == 1
restore

display as result "VALIDATION PASSED: 23_ch_24"
