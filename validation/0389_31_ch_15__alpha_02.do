* ----------------------------------------------------------------------------
* Validation script 0389: 31_ch_15__alpha_02
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 459 (Chapter 7)
* Variant: text: 'Raising the alpha() value buys a tighter band that misses
* more often'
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
net install conformalpred, from("https://raw.githubusercontent.com/ericabooth/conformalpred-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
sysuse nlsw88, clear
conformalpred, command(regress wage grade tenure) ///
    alpha(0.2) seed(20260706)

* ==================== Checks on what the text says =================
assert r(Q) < 5.77
gen byte _out = wage < cp_lower | wage > cp_upper if !missing(cp_lower)
summarize _out, meanonly
assert 100*r(mean) > 8.2

display as result "VALIDATION PASSED: 31_ch_15__alpha_02"
