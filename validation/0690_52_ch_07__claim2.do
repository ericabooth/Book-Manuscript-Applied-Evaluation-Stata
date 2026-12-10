* ----------------------------------------------------------------------------
* Validation script 0690: 52_ch_07__claim2
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 176 (Chapter 14)
* Claim: exercise 2: riskscan on occupation matches the hand count, and the
* industry assert would fail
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

* Packages this block uses, installed into the empty folder above
net install riskscan, from("https://raw.githubusercontent.com/ericabooth/riskscan-stata-public/main/") replace force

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
sysuse nlsw88, clear
egen cell = group(race married collgrad occupation), missing
bysort cell: gen k = _N
count if k == 1
local hand = r(N)
riskscan race married collgrad occupation

* ==================== Checks on what the text says =================
assert r(k1) == `hand'
assert !(r(cells) == 103 & r(k1) == 24 & r(below) == 87)

display as result "VALIDATION PASSED: 52_ch_07__claim2"
