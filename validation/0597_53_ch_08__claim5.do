* ----------------------------------------------------------------------------
* Validation script 0597: 53_ch_08__claim5
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 395 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L467): "Before writing
* anything, datadeposit estimates file sizes and stops if any file would pass
* 5 GB" (maxsize() lowers the limit). Validated 19.5.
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
* The text says this block stops with r(498).
capture noisily {
sysuse nlsw88, clear
datadeposit, to(big_deposit) maxsize(0.0000001)
}
assert _rc == 498
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
mata: st_numscalar("ex", direxists("big_deposit"))
assert ex == 0

display as result "VALIDATION PASSED: 53_ch_08__claim5"
