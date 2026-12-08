* ----------------------------------------------------------------------------
* Validation script 0170: 23_ch_21
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 564 (Chapter 5)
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* ==================== The block as printed =========================
local gh "https://raw.githubusercontent.com/ericabooth"
net install cxchangelog, ///
    from("`gh'/cxchangelog-stata-public/main/") replace force

* ==================== Checks on what the text says =================
preserve
capture noisily {
* the block installs cxchangelog, help file included, into this run's own new package folder
foreach f in cxchangelog.ado cxchangelog.sthlp {
    findfile `f'
    assert strpos(`"`r(fn)'"', `"$VALDIR"') == 1
}
* check (R2-E5, 2026-12-08): the install the text prints puts cxchangelog on the ado-path
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 23_ch_21"
