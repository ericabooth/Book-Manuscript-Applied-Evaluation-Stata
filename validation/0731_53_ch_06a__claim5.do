* ----------------------------------------------------------------------------
* Validation script 0731: 53_ch_06a__claim5
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 271 (Chapter 15)
* Claim: text: a copy of rateshrink.ado in the current folder comes before the
* installed one; the Line column gives the line each fault changes (107, 140,
* 66, 132, 80); reliability n/(n + alpha + beta), so kappa = alpha + beta; the
* one 0.1.2 test with a missing value (row 30) also used if or in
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
local gh "https://raw.githubusercontent.com/ericabooth"
copy "`gh'/rateshrink-stata-public/v0.1.3/rateshrink.ado" rateshrink.ado, replace
findfile rateshrink.ado
assert "`r(fn)'" == "./rateshrink.ado"
copy "`gh'/rateshrink-stata-public/454016d47a580a1eb16db3460f14e09c8abac609/test_rateshrink.do" t012.txt, replace
mata: a = cat("rateshrink.ado"); t = cat("t012.txt")
mata: st_numscalar("L1", regexm(a[107], "pbar.\*\(1 - .pbar.\)/.denominator. if"))
mata: st_numscalar("L2", regexm(a[140], "denominator./\(.denominator. \+ .a. \+ .b.\)"))
mata: st_numscalar("L3", regexm(a[66], "markout .touse. .success. .denominator."))
mata: st_numscalar("L4", regexm(a[132], "denominator. - .success. \+ .b., .phi.\)"))
mata: st_numscalar("L5", regexm(a[80], "denominator. > 0 if"))
mata: st_numscalar("nmiss", sum(regexm(t, "^replace [a-z]+ += \. ")))
mata: st_numscalar("ifin", sum(strpos(t, "rateshrink if unit <= 20,") :> 0) + sum(strpos(t, "rateshrink in 5/25,") :> 0))
mata: st_numscalar("row30", sum(strpos(t, "replace y = . in 30") :> 0))
erase rateshrink.ado

* ==================== Checks on what the text says =================
assert L1 & L2 & L3 & L4 & L5
assert nmiss == 1 & ifin == 2 & row30 == 1

display as result "VALIDATION PASSED: 53_ch_06a__claim5"
