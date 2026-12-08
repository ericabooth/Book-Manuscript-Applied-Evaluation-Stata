* ----------------------------------------------------------------------------
* Validation script 0159: 23_ch_17__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 459 (Chapter 5)
* Claim: text: the scan leaves r(K_items), r(N), r(N_gates), r(N_unbalanced);
* put assert r(N_unbalanced) == 0 in the do-file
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
use followup.dta, clear
surveymap, branch(employed) out("followup_journal.tsv") replace
assert r(N_unbalanced) == 0

* ==================== Checks on what the text says =================
assert r(K_items) == 8 & r(N) == 900 & r(N_gates) == 1 & r(N_unbalanced) == 0

display as result "VALIDATION PASSED: 23_ch_17__claim1"
