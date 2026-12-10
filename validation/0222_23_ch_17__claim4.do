* ----------------------------------------------------------------------------
* Validation script 0222: 23_ch_17__claim4
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 459 (Chapter 5)
* Claim: text: name refusal codes in nonresponse(98 99) and surveymap counts
* them as declined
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
use followup.dta, clear

* ==================== The block as printed =========================
replace hh_income = 99 if hh_income == .a
replace wage = 98 if wage == .a
surveymap, branch(employed) nonresponse(98 99) out("coded_journal.tsv") replace

* ==================== Checks on what the text says =================
assert r(N_unbalanced) == 0 & r(K_items) == 8
import delimited using "coded_journal.tsv", delimiters(tab) varnames(1) clear stringcols(_all)
assert n_nonresp == "290" & n_answered == "579" if class == "item" & var == "hh_income"
assert n_nonresp == "57" & n_answered == "457" if class == "item" & var == "wage"

display as result "VALIDATION PASSED: 23_ch_17__claim4"
