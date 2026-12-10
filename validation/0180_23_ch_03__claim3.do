* ----------------------------------------------------------------------------
* Validation script 0180: 23_ch_03__claim3
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 47 (Chapter 5)
* Claim: text: for string dummies the numbering runs in reverse order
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
net install undummy, from("https://raw.githubusercontent.com/ericabooth/undummy-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* ==================== The block as printed =========================
sysuse auto, clear
tab foreign, gen(fd)
tostring fd1 fd2, replace
undummy fd1 fd2, generate(origin) keepdummies

* ==================== Checks on what the text says =================
assert origin == 2 if fd1 == "1"
assert origin == 1 if fd2 == "1"

display as result "VALIDATION PASSED: 23_ch_03__claim3"
