* ----------------------------------------------------------------------------
* Validation script 0044: 12_ch_14__claim2
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 445 (Chapter 2)
* Claim: text: since Stata 19, xtreg, fe accepts several variables in absorb()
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
if c(stata_version) < 18.5 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: since StataNow 18.5 and Stata 19, xtreg, fe accepts absorb()"
    exit
}

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
sysuse nlsw88, clear
xtset idcode
xtreg wage hours ttl_exp, fe absorb(industry occupation)

display as result "VALIDATION PASSED: 12_ch_14__claim2"
