* ----------------------------------------------------------------------------
* Validation script 0228: 23_ch_19
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 513 (Chapter 5)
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

* -- earlier block 23_ch_17 (23_ch05.tex:466)
do "$BOOKROOT/code/ch05_demo_inputs.do"
use followup.dta, clear
surveymap, branch(employed) out("followup_journal.tsv") replace
surveymap draw                       // the flow map, in your browser
surveymap band, saving("bands.png")  // one column per item, any length
surveymap export, saving("tracker.xlsx") replace

* ==================== The block as printed =========================
* the inputs: wage answers, the sample, the employed lane
quietly count if !missing(wage)
local n_answered = r(N)
local N = _N
quietly count if employed == 1
local nlane = r(N)

* what the receipt reports, for item v of N respondents in scope
local pct = 100 * `n_answered' / `N'          //  wage: 100 * 457 / 900 = 50.8%

* what a lane of the flow map reports, for a lane of size nlane
local rt  = 100 * `n_answered' / `nlane'      //  wage: 100 * 457 / 514 = 88.9%

* ==================== Checks on what the text says =================
assert `n_answered' == 457 & `N' == 900 & `nlane' == 514
assert abs(`pct' - (50.8)) <= .05
assert abs(`rt' - (88.9)) <= .05

display as result "VALIDATION PASSED: 23_ch_19"
