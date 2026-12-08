* ----------------------------------------------------------------------------
* Validation script 0175: 23_ch_23
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 591 (Chapter 5)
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
ssc install datadictionary, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* ==================== The block as printed =========================
sysuse auto, clear
datadictionary, excel(auto_codebook) replace

* ==================== Checks on what the text says =================
confirm file "auto_codebook.xlsx"
assert r(nvars) == 12
preserve
import excel using "auto_codebook.xlsx", sheet("Variables") firstrow clear allstring
assert abs(real(pctmiss) - 6.8) <= .05 if name == "rep78"
assert real(pctmiss) == 0 if name != "rep78"
assert real(distinct) == 2 if name == "foreign"
assert strpos(examples, "Domestic") & strpos(examples, "Foreign") if name == "foreign"
assert real(distinct) == 74 if name == "make"
restore

display as result "VALIDATION PASSED: 23_ch_23"
