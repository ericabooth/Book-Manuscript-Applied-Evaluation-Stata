* ----------------------------------------------------------------------------
* Validation script 0614: 51_ch_07__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 261 (Chapter 13)
* Claim: text (51_ch13.tex:289): Stata on macOS expands ~ to the home folder,
* and a Python helper given the same path does not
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

* -- setup for this block
if !strpos(c(machine_type), "Mac") {
    display "VALIDATION SKIPPED: the text describes Stata on macOS"
    exit
}

* ==================== The block as printed =========================
sysuse auto, clear
save "~/tilde_check_vt.dta", replace
python: import os; print(os.path.exists('~/tilde_check_vt.dta'), os.path.exists(os.path.expanduser('~/tilde_check_vt.dta')))

* ==================== Checks on what the text says =================
local home : env HOME
confirm file "`home'/tilde_check_vt.dta"
python: import os; assert not os.path.exists('~/tilde_check_vt.dta')
python: import os; assert os.path.exists(os.path.expanduser('~/tilde_check_vt.dta'))
erase "`home'/tilde_check_vt.dta"

display as result "VALIDATION PASSED: 51_ch_07__claim2"
