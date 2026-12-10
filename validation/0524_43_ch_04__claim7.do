* ----------------------------------------------------------------------------
* Validation script 0524: 43_ch_04__claim7
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 157 (Chapter 11)
* Claim: prose claim (audit 2026-12-05): margin: a put with two sources stops
* before any sign-in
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: googlesheets needs Stata 17 or later"
    exit
}

* Packages this block uses, installed into the empty folder above
net install googlesheets, from("https://raw.githubusercontent.com/ericabooth/googlesheets-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
global output "$VALDIR/output"
capture mkdir "$output"
* -- earlier block 43_ch_04 (43_ch11.tex:157)
local gh "https://raw.githubusercontent.com/ericabooth"
net install googlesheets, ///
    from("`gh'/googlesheets-stata-public/main/") replace force

* ==================== The block as printed =========================
* The text says this block stops with r(198).
capture noisily {
googlesheets put using "1AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdEF", sheet("CHR states 2025") cell(N3) value(5) string("five")
}
assert _rc == 198
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 43_ch_04__claim7"
