* ----------------------------------------------------------------------------
* Validation script 0490: 51_ch_08__claim3
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 295 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): text: line breaks split rows; quote +
* bindquote(strict) keeps them in one row (same on 16.1)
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
set obs 3
gen id = _n
gen str60 txt = "open answer"
replace txt = "first line" + char(10) + "second line" in 2
export delimited using nl_plain.csv, replace
export delimited using nl_quote.csv, replace quote
import delimited using nl_plain.csv, clear varnames(1)
local n_plain = _N
import delimited using nl_quote.csv, clear varnames(1)
local n_quote_default = _N
import delimited using nl_quote.csv, clear varnames(1) bindquote(strict)
local n_fixed = _N

* ==================== Checks on what the text says =================
assert `n_plain' == 4
assert `n_quote_default' == 4
assert `n_fixed' == 3

display as result "VALIDATION PASSED: 51_ch_08__claim3"
