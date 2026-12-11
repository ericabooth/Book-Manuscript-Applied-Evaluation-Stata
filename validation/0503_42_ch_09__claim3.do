* ----------------------------------------------------------------------------
* Validation script 0503: 42_ch_09__claim3
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 316 (Chapter 10)
* Claim: text: before Stata 19 a hex color prints a note and draws the default
* color; from 19 on it draws the hex color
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
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse auto, clear
log using hexnote.log, text replace name(hx)
scatter mpg weight, mcolor("#E69F00")
log close hx
graph export cud_hex_any.svg, replace

* ==================== Checks on what the text says =================
mata: st_local("h", strofreal(sum(strpos(cat("cud_hex_any.svg"), "E69F00") :> 0)))
mata: st_local("n", strofreal(sum(strpos(cat("hexnote.log"), "named style # E69F00 not found") :> 0)))
display "SVG lines with E69F00: `h'; note lines: `n'"
if c(stata_version) < 19 assert `h' == 0 & `n' > 0
else assert `h' > 0 & `n' == 0

display as result "VALIDATION PASSED: 42_ch_09__claim3"
