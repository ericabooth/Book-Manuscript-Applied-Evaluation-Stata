* ----------------------------------------------------------------------------
* Validation script 0596: 53_ch_08__claim4
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 397 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L465 margin): "The replace
* option overwrites a deposit and refuses to touch a folder that is not a
* deposit." Validated 19.5.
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
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace force

* ==================== The block as printed =========================
* The text says this block stops with r(602).
capture noisily {
capture mkdir notdep
file open f using notdep/keep.txt, write replace
file write f "precious" _n
file close f
sysuse nlsw88, clear
datadeposit, to(notdep) replace
}
assert _rc == 602
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
confirm file "notdep/keep.txt"

display as result "VALIDATION PASSED: 53_ch_08__claim4"
