* ----------------------------------------------------------------------------
* Validation script 0554: 52_ch_10
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 296 (Chapter 14)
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

* Packages this block uses, installed into the empty folder above
net install suppress, from("https://raw.githubusercontent.com/ericabooth/suppress-stata-public/main/") replace force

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
* -- earlier block 52_ch_01 (52_ch14.tex:66)
sysuse nlsw88, clear
egen cell = group(race married collgrad ///
    industry), missing
bysort cell: gen k = _N
label var k "people sharing this quasi-id cell"

* ==================== The block as printed =========================
* contract: one row per collgrad-industry cell, count in n
contract collgrad industry if industry<=4, ///
    zero freq(n)
suppress n, threshold(5) by(industry) ///
    complementary gens(n_pub)

* ==================== Checks on what the text says =================
return list
list, noobs
assert r(n_primary) == 3 & r(n_complementary) == 2 & r(n_unprotected) == 1
assert n_pub == "<5" if collgrad == 1 & inlist(industry, 1, 3)
assert n_pub == "<5" if collgrad == 0 & industry == 2
assert n_pub == "*" if collgrad == 0 & inlist(industry, 1, 3)
assert n_pub == "0" if collgrad == 1 & industry == 2
assert n_pub == string(n) if industry == 4
count if inlist(n_pub, "<5", "*")
assert r(N) == 5
assert _N == 8

display as result "VALIDATION PASSED: 52_ch_10"
