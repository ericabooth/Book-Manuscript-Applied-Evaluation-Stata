* ----------------------------------------------------------------------------
* Validation script 0432: 43_ch_16__claim1
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 363 (Chapter 11)
* Claim: do-file section 8: no Form Responses 1 tab, so the note prints and no
* import runs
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

* ==================== The block as printed =========================
capture program drop googlesheets
program define googlesheets, rclass
    gettoken sub 0 : 0, parse(", ")
    if "`sub'" == "list" return local sheets "$FAKE_TABS"
    else display "@@FAKEGS " "`sub'"
end
global FAKE_TABS "CHR states 2025|Top15 uninsured"
capture log close fk
log using fk.log, text replace name(fk)
googlesheets list, spreadsheet("$SS")
if strpos("|" + `"`r(sheets)'"' + "|", "|Form Responses 1|") == 0 {
    display as text "No Form Responses 1 tab in this Sheet: link a"
    display as text "  Google Form to it to run the two imports."
}
else {
    * Last 50 responses only (a cron-friendly, quota-cheap pull):
    googlesheets import using "$SS", ///
        sheet("Form Responses 1") firstrow clear tail(50)

    * Everything submitted on or after a cutoff timestamp:
    googlesheets import using "$SS", ///
        sheet("Form Responses 1") firstrow clear ///
        since(Timestamp=2026-07-04 12:00:00)
}

di "DONE"
log close fk

* ==================== Checks on what the text says =================
mata: L = cat("fk.log")
mata: st_numscalar("nn", sum(L :== "No Form Responses 1 tab in this Sheet: link a"))
mata: st_numscalar("ni", sum(L :== "@@FAKEGS import"))
assert nn == 1
assert ni == 0

display as result "VALIDATION PASSED: 43_ch_16__claim1"
