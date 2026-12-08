* ----------------------------------------------------------------------------
* Validation script 0306: 31_ch_19
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 509 (Chapter 7)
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
net install hlmr2, from("https://raw.githubusercontent.com/ericabooth/hlmr2-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 31_ch_17 (31_ch07.tex:485)
sysuse nlsw88, clear
mixed wage grade age || industry:
estat icc

* ==================== The block as printed =========================
mixed wage grade age || industry:
hlmr2

* ==================== Checks on what the text says =================
assert abs(r(r2_m) - 0.107) < .0005 & abs(r(r2_c) - 0.186) < .0005
assert abs(100*(r(r2_c) - r(r2_m)) - 7.9) < .05

display as result "VALIDATION PASSED: 31_ch_19"
