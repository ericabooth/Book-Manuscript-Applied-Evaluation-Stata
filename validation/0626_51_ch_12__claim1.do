* ----------------------------------------------------------------------------
* Validation script 0626: 51_ch_12__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 370 (Chapter 13)
* Claim: text: dyndoc fills <<dd_display>> values into a Markdown report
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
tempname f
file open `f' using dd_test.md, write replace text
file write `f' "<<dd_do: quietly>>" _n "sysuse nlsw88, clear" _n
file write `f' "summarize wage" _n "<</dd_do>>" _n
file write `f' "Mean wage: <<dd_display: %4.2f r(mean)>>" _n
file close `f'
dyndoc dd_test.md, replace

* ==================== Checks on what the text says =================
local t = fileread("dd_test.html")
assert strpos(`"`t'"', "Mean wage: 7.77") > 0

display as result "VALIDATION PASSED: 51_ch_12__claim1"
