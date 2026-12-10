* ----------------------------------------------------------------------------
* Validation script 0077: 12_ch_14__claim5
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 455 (Chapter 2)
* Claim: margin: fralias add makes an alias that follows the linked frame (no
* copy)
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

* -- setup for this block
if c(stata_version) < 18 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: fralias add is in Stata 18 and later"
    exit
}

* ==================== The block as printed =========================
sysuse auto, clear
gen id = _n
frame put id price, into(p)
rename price price0
frlink 1:1 id, frame(p)
fralias add price, from(p)

* ==================== Checks on what the text says =================
mata: st_local("al", strofreal(st_isalias(st_varindex("price"))))
assert `al' == 1
* an alias, not a copy: a change in the linked frame shows through
frame p: replace price = price + 1000 in 1
assert price[1] == price0[1] + 1000

display as result "VALIDATION PASSED: 12_ch_14__claim5"
