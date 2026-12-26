* ----------------------------------------------------------------------------
* Validation script 0797: 60_ap_09a
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 335 (Appendices)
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

* -- setup for this block
* If SSC does not list driftcheck yet, install it from its repository
capture noisily ssc install driftcheck, all replace
if _rc {
    net install driftcheck, from("https://raw.githubusercontent.com/ericabooth/driftcheck-stata-public/main/") replace
    net get driftcheck, from("https://raw.githubusercontent.com/ericabooth/driftcheck-stata-public/main/") replace
}
import delimited using driftcheck_key.csv, clear
driftcheck freeze using notes_ref, note("barrier codes checked by hand, p03.txt")

* ==================== The block as printed =========================
import delimited using driftcheck_rerun.csv, clear
capture noisily driftcheck barrier using notes_ref, id(id) ///
    minagree(0.95) saving(drift_scorecard.xlsx, replace)

* ==================== Checks on what the text says =================
assert _rc == 9
confirm file drift_scorecard.xlsx
import excel using drift_scorecard.xlsx, firstrow clear
assert _N == 13

display as result "VALIDATION PASSED: 60_ap_09a"
