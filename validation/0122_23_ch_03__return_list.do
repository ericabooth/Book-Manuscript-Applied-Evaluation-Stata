* ----------------------------------------------------------------------------
* Validation script 0122: 23_ch_03__return_list
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 47 (Chapter 5)
* Variant: text: return list right after undummy reports r(k), r(base),
* r(generate)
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
undummy fd1 fd2, generate(origin) varnames
return list

* ==================== Checks on what the text says =================
assert r(k) == 2
assert "`r(base)'" == "fd1"
assert "`r(generate)'" == "origin"

display as result "VALIDATION PASSED: 23_ch_03__return_list"
