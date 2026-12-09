* ----------------------------------------------------------------------------
* Validation script 0595: 53_ch_08__claim8
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 394 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L467): "and a file that is not
* a table is refused with the reason". Validated 19.5.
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
* The text says this block stops with r(610).
capture noisily {
file open f using notes.txt, write replace
file write f "Meeting notes. We talked about the survey." _n
file write f "Next steps: call the vendor, then send the draft." _n
file write f "The wording of question 4 needs work!" _n
file close f
datadeposit, files("notes.txt") to(notes_deposit)
}
assert _rc == 610
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 53_ch_08__claim8"
