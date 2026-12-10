* ----------------------------------------------------------------------------
* Validation script 0244: 23_ch_25
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 628 (Chapter 5)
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
use staff, clear
datadictionary, excel(staff_extract_codebook) ///
    dofile(staff_relabel) replace
export delimited using staff.csv, nolabel replace

* ==================== Checks on what the text says =================
assert "`r(dofile)'" == "staff_relabel.do" & "`r(xlsx)'" == "staff_extract_codebook.xlsx"
confirm file "`r(dofile)'"
confirm file "staff_extract_codebook.xlsx"
confirm file "staff_relabel.do"
confirm file "staff.csv"
* the relabel file turns varabbrev off and guards every line that names a variable
mata: L = strtrim(cat("staff_relabel.do"))
mata: st_local("ok", strofreal(anyof(L, "set varabbrev off")))
mata: st_local("nbad", strofreal(sum(regexm(L, "^(label variable|label values|recast|format|char define [a-z0-9_]+\[(srctag|module)) "))))
mata: st_local("ncap", strofreal(sum(regexm(L, "^capture (label variable|label values|recast|format) "))))
assert `ok' & `nbad' == 0 & `ncap' > 0

display as result "VALIDATION PASSED: 23_ch_25"
