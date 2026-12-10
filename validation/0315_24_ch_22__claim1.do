* ----------------------------------------------------------------------------
* Validation script 0315: 24_ch_22__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 536 (Chapter 6)
* Claim: text: most common pattern (3 percent) is a single first-wave
* appearance, next a single last-wave one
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_22 (24_ch06.tex:536)
webuse nlswork, clear
xtset idcode year
xtdescribe, patterns(0)

* ==================== The block as printed =========================
xtdescribe

* ==================== Checks on what the text says =================
preserve
keep idcode year
gen byte one = 1
quietly reshape wide one, i(idcode) j(year)
egen str20 pat = concat(one*)
contract pat
gsort -_freq
assert pat[1] == "1" + 14*"."
assert pat[2] == 14*"." + "1"
assert abs(100*_freq[1]/4711 - 3) < 0.5
restore

display as result "VALIDATION PASSED: 24_ch_22__claim1"
