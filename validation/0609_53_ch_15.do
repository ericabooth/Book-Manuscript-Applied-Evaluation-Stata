* ----------------------------------------------------------------------------
* Validation script 0609: 53_ch_15
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 514 (Chapter 15)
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
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace force

* ==================== The block as printed =========================
local gh "https://raw.githubusercontent.com/ericabooth"
net install datadeposit, ///
    from("`gh'/datadeposit/main/") replace force

* ==================== Checks on what the text says =================
preserve
capture noisily {
* the block installs datadeposit, help file included, into this run's own new package folder
foreach f in datadeposit.ado datadeposit.sthlp {
    findfile `f'
    assert strpos(`"`r(fn)'"', `"$VALDIR"') == 1
}
* check (R2-E5, 2026-12-08): the install the text prints puts datadeposit on the ado-path
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
which datadeposit

display as result "VALIDATION PASSED: 53_ch_15"
