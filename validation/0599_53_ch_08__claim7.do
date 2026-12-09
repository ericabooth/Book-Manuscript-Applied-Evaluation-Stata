* ----------------------------------------------------------------------------
* Validation script 0599: 53_ch_08__claim7
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 399 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L467): "A pipe-delimited export
* named .txt deposits correctly, a column of ZIP codes keeps its leading
* zeros". Validated 19.5.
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
file open f using responses.txt, write replace
file write f "id|zip|score" _n
file write f "1|01234|3.5" _n
file write f "2|00501|4" _n
file write f "3|78701|2.25" _n
file close f
datadeposit, files("responses.txt") to(resp_deposit)
datadeposit use resp_deposit, clear

* ==================== Checks on what the text says =================
assert _N == 3
confirm string variable zip
assert zip[1] == "01234" & zip[2] == "00501"

display as result "VALIDATION PASSED: 53_ch_08__claim7"
