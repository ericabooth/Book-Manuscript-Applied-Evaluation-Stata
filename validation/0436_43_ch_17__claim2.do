* ----------------------------------------------------------------------------
* Validation script 0436: 43_ch_17__claim2
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 371 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): applied example as corrected:
* datadictionary saves the dictionary as a dataset with saving()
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
ssc install datadictionary, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global output "$VALDIR/output"
capture mkdir "$output"

* -- setup for this block
clear
input str10 site str10 week_of enrolled str12 status
"Eastside" "2026-07-14" 14 "complete"
"Westside" "2026-07-21" 9 "in progress"
end

* ==================== The block as printed =========================
datadictionary, excel(dictionary.xlsx) saving(dictionary.dta) replace

* ==================== Checks on what the text says =================
use dictionary.dta, clear
assert _N == 4
confirm variable name type varlab examples

display as result "VALIDATION PASSED: 43_ch_17__claim2"
