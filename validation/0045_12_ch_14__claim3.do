* ----------------------------------------------------------------------------
* Validation script 0045: 12_ch_14__claim3
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 445 (Chapter 2)
* Claim: margin: in Stata 18 and later, fralias add makes a linked frame's
* variable available without copying it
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
if c(stata_version) < 18 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: fralias add is in Stata 18 and later"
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
sysuse auto, clear
gen id = _n
frame put id price, into(p)
rename price price0
frlink 1:1 id, frame(p)
fralias add price, from(p)

* ==================== Checks on what the text says =================
assert price == price0
confirm variable price

display as result "VALIDATION PASSED: 12_ch_14__claim3"
