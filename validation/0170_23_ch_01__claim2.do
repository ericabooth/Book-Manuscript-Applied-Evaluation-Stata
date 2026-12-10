* ----------------------------------------------------------------------------
* Validation script 0170: 23_ch_01__claim2
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 22 (Chapter 5)
* Claim: Exercise 1 and the margin note: char define stores the wording, char
* list reads it back, and it survives save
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- earlier block 23_ch_01 (23_ch05.tex:22)
local sheet "https://docs.google.com/spreadsheets/d/1BxiMVs0XRA5nFMdKvBdBZjgmUUqptlbs74OgvE2upms"
import delimited "`sheet'/export?format=csv&gid=0", ///
    varnames(1) encoding("utf-8") clear

* ==================== The block as printed =========================
char define major[question] "What is your major?"
char list major[]
save sheet_export.dta, replace
use sheet_export.dta, clear
char list major[]

* ==================== Checks on what the text says =================
assert `"`: char major[question]'"' == "What is your major?"

display as result "VALIDATION PASSED: 23_ch_01__claim2"
