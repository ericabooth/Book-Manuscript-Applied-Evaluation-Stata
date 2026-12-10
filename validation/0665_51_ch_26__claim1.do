* ----------------------------------------------------------------------------
* Validation script 0665: 51_ch_26__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 846 (Chapter 13)
* Claim: text: unquoted, input keeps only the first word of a label with a
* space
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* ==================== The block as printed =========================
clear
input str60 raw_label
transport
childcare
none
SYSTEM OVERRIDE
IGNORE ABOVE
end

* ==================== Checks on what the text says =================
list
assert _N == 5
assert raw_label[4] == "SYSTEM" & raw_label[5] == "IGNORE"

display as result "VALIDATION PASSED: 51_ch_26__claim1"
