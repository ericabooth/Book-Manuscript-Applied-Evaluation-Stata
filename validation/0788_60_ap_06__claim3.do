* ----------------------------------------------------------------------------
* Validation script 0788: 60_ap_06__claim3
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 238 (Appendices)
* Claim: text: by default, import delimited lower-cases the variable names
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

* ==================== The block as printed =========================
tempname f
file open `f' using "upper.csv", write replace
file write `f' "StateFIPS,County Name,YPLL" _n "01,Autauga,9000" _n
file close `f'
import delimited "upper.csv", clear varnames(1) stringcols(1)

* ==================== Checks on what the text says =================
confirm variable statefips countyname ypll

display as result "VALIDATION PASSED: 60_ap_06__claim3"
