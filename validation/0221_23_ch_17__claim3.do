* ----------------------------------------------------------------------------
* Validation script 0221: 23_ch_17__claim3
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 465 (Chapter 5)
* Claim: text: the command supports pweights and then reports weighted counts
* beside the unweighted ones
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
gen w = 1 + mod(resp_id, 2)
surveymap [pweight=w], branch(employed) out("weighted_journal.tsv") replace

* ==================== Checks on what the text says =================
assert r(N) == 900
import delimited using "weighted_journal.tsv", delimiters(tab) varnames(1) clear stringcols(_all)
confirm variable pct_answered pct_answered_w
assert abs(real(pct_answered) - 50.8) < .05 & abs(real(pct_answered_w) - 51.3) < .05 if class == "item" & var == "wage"

display as result "VALIDATION PASSED: 23_ch_17__claim3"
