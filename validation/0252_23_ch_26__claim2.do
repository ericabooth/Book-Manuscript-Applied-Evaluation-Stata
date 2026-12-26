* ----------------------------------------------------------------------------
* Validation script 0252: 23_ch_26__claim2
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 653 (Chapter 5)
* Claim: text: a column the collaborator renamed or dropped is skipped instead
* of being matched to the wrong variable (run with varabbrev on, Stata's
* default)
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace
ssc install datadictionary, replace
ssc install srctag, replace
ssc install surveymap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- earlier block 23_ch_25 (23_ch05.tex:641)
do "$BOOKROOT/code/ch05_demo_inputs.do"
use staff, clear
datadictionary, excel(staff_extract_codebook) ///
    dofile(staff_relabel) replace
export delimited using staff.csv, nolabel quote replace

* -- setup for this block
import delimited using staff.csv, varnames(1) case(preserve) ///
    bindquote(strict) clear
rename q4 q4_manage          // renamed header
gen byte overworked = q4_manage <= 2   // a derived column they added
export delimited using staff_edited.csv, nolabel quote replace

* ==================== The block as printed =========================
set varabbrev on
import delimited using staff_edited.csv, varnames(1) case(preserve) clear
do staff_relabel

* ==================== Checks on what the text says =================
assert c(varabbrev) == "on"
* q4 was renamed q4_manage: abbreviation must not attach q4's labels to q4_manage
assert "`: value label q4_manage'" == ""
assert `"`: variable label q4_manage'"' != "My workload is manageable"
assert "`: value label q2'" == "agree4"

display as result "VALIDATION PASSED: 23_ch_26__claim2"
