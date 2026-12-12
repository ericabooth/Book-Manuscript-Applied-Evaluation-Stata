* ----------------------------------------------------------------------------
* Validation script 0728: 53_ch_06a__claim2
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 271 (Chapter 15)
* Claim: text: version line 0.2.0 11dec2026; thirteen test blocks; reference
* values computed in Python, 12 significant digits, relative difference below
* 1e-9; the exact option in the w12 test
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
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace force

* ==================== The block as printed =========================
copy "https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/rateshrink.ado" rs_ado.txt, replace
copy "https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/test_rateshrink.do" rs_test.txt, replace
mata: a = cat("rs_ado.txt"); t = cat("rs_test.txt")
mata: st_numscalar("v13", strpos(a[1], "*! version 0.2.0  11dec2026") == 1)
mata: st_numscalar("nblk", sum(regexm(t, "^display as text .T(EST|est) [0-9]+:")))
mata: st_numscalar("ref", sum(strpos(t, "assert reldif(r(alpha), 1.78045250415) < 1e-9") :> 0))
mata: st_numscalar("py", sum(strpos(t, "computed in Python") :> 0))
mata: st_numscalar("exact", sum(strpos(t, "capture confirm variable w12, exact") :> 0))

* ==================== Checks on what the text says =================
assert v13 == 1 & nblk == 13 & ref == 1 & py == 1 & exact >= 1

display as result "VALIDATION PASSED: 53_ch_06a__claim2"
