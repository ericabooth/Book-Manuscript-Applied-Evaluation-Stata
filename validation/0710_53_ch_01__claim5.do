* ----------------------------------------------------------------------------
* Validation script 0710: 53_ch_01__claim5
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 53 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L68 margin): "code with version
* 8 at the top still runs unchanged decades later". Validated 19.5 (also
* passes on 16.1).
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

* ==================== The block as printed =========================
capture program drop old8
program define old8
    version 8
    syntax
    sysuse auto, clear
    generate u8 = uniform()
    summarize u8
end
set seed 1
old8

* ==================== Checks on what the text says =================
assert r(N) == 74

display as result "VALIDATION PASSED: 53_ch_01__claim5"
