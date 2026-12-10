* ----------------------------------------------------------------------------
* Validation script 0501: 42_ch_09__claim1
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 319 (Chapter 10)
* Claim: text: hex color in double quotes with a leading # (Stata 19 and
* later)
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
if c(stata_version) < 19 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: hex colors need Stata 19 and later"
    exit
}

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse auto, clear
scatter mpg weight, mcolor("#E69F00")
graph export cud_hex.svg, replace

* ==================== Checks on what the text says =================
mata: st_local("h", strofreal(sum(strpos(cat("cud_hex.svg"), "E69F00") :> 0)))
display "hex lines: `h'"
assert `h' > 0

display as result "VALIDATION PASSED: 42_ch_09__claim1"
