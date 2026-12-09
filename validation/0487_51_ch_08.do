* ----------------------------------------------------------------------------
* Validation script 0487: 51_ch_08
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 300 (Chapter 13)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* ==================== The block as printed =========================
* The text says StataNow 19.5 runs this block and prints "PASS: the option is accepted",
* while Stata 16.1 stops with r(9). Releases between are not
* described, so either outcome passes there.
capture noisily {
* test_options.do: run it under every Stata version you have
capture program drop optdemo
program define optdemo
    syntax , [PLOT2STyle]
    display as text "option accepted"
end
rcof "noisily optdemo, plot2style" == 0
display as result "PASS: the option is accepted"
}
global VAL_BLKRC = _rc
if c(stata_version) < 17 assert $VAL_BLKRC == 9
else if c(stata_version) >= 19 assert $VAL_BLKRC == 0
else assert inlist($VAL_BLKRC, 0, 9)

display as result "VALIDATION PASSED: 51_ch_08"
