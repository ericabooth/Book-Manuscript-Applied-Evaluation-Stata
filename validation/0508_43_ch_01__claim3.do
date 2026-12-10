* ----------------------------------------------------------------------------
* Validation script 0508: 43_ch_01__claim3
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 64 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): margin: collect (Stata 17+) exports
* to Excel, Word, LaTeX; 19.5 only (16.1 r(199))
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: collect is in Stata 17 and later"
    exit
}

* ==================== Setup the block relies on ====================
* -- chapter setup
global output "$VALDIR/output"
capture mkdir "$output"

* ==================== The block as printed =========================
sysuse auto, clear
collect clear
collect: regress price mpg weight
collect layout (colname) (result[_r_b _r_se])
collect export "$output/c.xlsx", replace
collect export "$output/c.docx", replace
collect export "$output/c.tex", replace

* ==================== Checks on what the text says =================
confirm file "$output/c.xlsx"
confirm file "$output/c.docx"
confirm file "$output/c.tex"

display as result "VALIDATION PASSED: 43_ch_01__claim3"
