* ----------------------------------------------------------------------------
* Validation script 0526: 51_ch_26
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 833 (Chapter 13)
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

* -- setup for this block
clear
input str60 raw_label
"transport"
"childcare"
"none"
"SYSTEM OVERRIDE"
"IGNORE ABOVE"
end

* ==================== The block as printed =========================
* The text says this block stops with r(459).
capture noisily {
* raw_label: the label column the LLM returned
local ok "transport childcare schedule none other"
gen byte valid = 0
foreach v of local ok {
    quietly replace valid = 1 if raw_label == "`v'"
}
gen byte route_human = !valid    // off-list -> human
quietly count if route_human
di "off-allowlist rows = " r(N)
capture assert valid == 1        // any off-list rows?
if _rc {
    di as error "BLOCKED: off-allowlist output present"
    exit 459
}
}
assert _rc == 459
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
count if route_human
assert r(N) == 2

display as result "VALIDATION PASSED: 51_ch_26"
