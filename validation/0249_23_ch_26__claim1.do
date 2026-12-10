* ----------------------------------------------------------------------------
* Validation script 0249: 23_ch_26__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 640 (Chapter 5)
* Claim: text: the dictionary() option writes a legacy infile dictionary
* (.dct) that records only storage type and variable label; the box: it
* returns r(dct)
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
use staff, clear
datadictionary, dictionary(staff) replace
assert "`r(dct)'" == "staff.dct"
export delimited using staff.txt, delimiter(tab) nolabel quote replace
infile using staff.dct, clear

* ==================== Checks on what the text says =================
assert _N == 180 & c(k) == 6
confirm byte variable q2 q4
assert `"`: variable label q4'"' == "My workload is manageable"
* storage type and variable label only: no value label comes back
assert "`: value label q2'" == ""

display as result "VALIDATION PASSED: 23_ch_26__claim1"
