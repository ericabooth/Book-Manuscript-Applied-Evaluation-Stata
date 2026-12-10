* ----------------------------------------------------------------------------
* Validation script 0069: 12_ch_12
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 367 (Chapter 2)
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
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
capture log close mylog

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
capture log close mylog
assert _rc != 0
log using `"$output/crashed_run.log"', name(mylog) replace text
capture log using `"$output/next_run.log"', name(mylog) replace text
assert _rc != 0
capture log close mylog
assert _rc == 0
capture log close mylog
assert _rc != 0
log using `"$output/next_run.log"', name(mylog) replace text
log close mylog
* prose claim (R2-E5, 2026-12-08): Text: "with capture guarding the close, so a half-open log left by a crashed run cannot stop the next run"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 12_ch_12"
