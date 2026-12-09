* ----------------------------------------------------------------------------
* Validation script 0476: 51_ch_03__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 130 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): box: one in-memory datadictionary
* call records types, labels, missingness, examples, srctag; saving() writes a
* dataset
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
ssc install srctag, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* -- setup for this block
sysuse auto, clear
char make[source] "auto.dta (Stata example data)"

* ==================== The block as printed =========================
datadictionary, excel(codebook.xlsx) replace
datadictionary, excel(codebook.xlsx) saving(codebook.dta) replace

* ==================== Checks on what the text says =================
confirm file codebook.xlsx
use codebook.dta, clear
confirm variable name type vallab pctmiss examples srctag
assert srctag == "auto.dta (Stata example data)" if name == "make"

display as result "VALIDATION PASSED: 51_ch_03__claim2"
