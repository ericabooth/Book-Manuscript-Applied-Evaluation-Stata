* ----------------------------------------------------------------------------
* Validation script 0343: 24_ch_25__claim5
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 592 (Chapter 6)
* Claim: text: 'If you know the stub, name it yourself, as in reshapehelper,
* to(long) stubs(inc) i(id) j(sex)'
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
ssc install reshapehelper, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
clear
input id kids incm incf
1 0 5000 5500
2 1 2000 2200
3 2 3000 2000
end

* ==================== The block as printed =========================
reshapehelper, to(long) stubs(inc) i(id) j(sex)

* ==================== Checks on what the text says =================
assert strpos("`r(cmd)'", "reshape long inc") == 1 & strpos("`r(cmd)'", "string") > 0 & r(tested) == 1

display as result "VALIDATION PASSED: 24_ch_25__claim5"
