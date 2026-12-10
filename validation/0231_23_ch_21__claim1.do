* ----------------------------------------------------------------------------
* Validation script 0231: 23_ch_21__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 564 (Chapter 5)
* Claim: text: the printed install line installs cxchangelog (run after
* removing the copy the script's own package step installed, so the printed
* line is what installs it)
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
capture ado uninstall cxchangelog
capture which cxchangelog
assert _rc
local gh "https://raw.githubusercontent.com/ericabooth"
net install cxchangelog, ///
    from("`gh'/cxchangelog-stata-public/main/") replace force
findfile cxchangelog.ado
assert strpos(`"`r(fn)'"', `"$VALDIR"') == 1
findfile cxchangelog.sthlp
assert strpos(`"`r(fn)'"', `"$VALDIR"') == 1

display as result "VALIDATION PASSED: 23_ch_21__claim1"
