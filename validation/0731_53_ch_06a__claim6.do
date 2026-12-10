* ----------------------------------------------------------------------------
* Validation script 0731: 53_ch_06a__claim6
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 271 (Chapter 15)
* Claim: text (53_ch15.tex:217): six test blocks in 0.1.1, a seventh (ci(0)
* rejected) with 0.1.2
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
copy "https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/2e0efa0fcc1cc2530f5c9762d08ea46d638ddb31/test_rateshrink.do" t011.txt, replace
copy "https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/454016d47a580a1eb16db3460f14e09c8abac609/test_rateshrink.do" t012.txt, replace
mata: t1 = cat("t011.txt"); t2 = cat("t012.txt")
mata: h2 = select(1::rows(t2), regexm(t2, "^display as text .T(EST|est) [0-9]+:"))
mata: st_numscalar("n011", sum(regexm(t1, "^display as text .T(EST|est) [0-9]+:"))); st_numscalar("n012", rows(h2))
mata: seg = t2[|h2[rows(h2)] \ rows(t2)|]; st_numscalar("is7", regexm(t2[h2[rows(h2)]], "T(EST|est) 7:"))
mata: st_numscalar("c0", any(strpos(seg, "ci(0)") :> 0))

* ==================== Checks on what the text says =================
assert n011 == 6 & n012 == 7 & is7 == 1 & c0 == 1

display as result "VALIDATION PASSED: 53_ch_06a__claim6"
