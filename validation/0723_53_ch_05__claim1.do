* ----------------------------------------------------------------------------
* Validation script 0723: 53_ch_05__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 240 (Chapter 15)
* Claim: prose claim (audit 2026-12-05; since 2026-12-15 the check reads the
* quoted line from the text): "The .ado header opens with a version line, *!
* version ..."; the installed rateshrink.ado must open with that line.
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

* ==================== Setup the block relies on ====================
* -- earlier block 53_ch_05 (53_ch15.tex:240)
local gh "https://raw.githubusercontent.com/ericabooth"
net install rateshrink, ///
    from("`gh'/rateshrink-stata-public/main/") replace force

* ==================== The block as printed =========================
findfile rateshrink.ado
local fn "`r(fn)'"

* ==================== Checks on what the text says =================
* the version line the text quotes, read from the chapter, must open the installed .ado
mata: _s = invtokens(cat("$BOOKROOT/LaTeXBookCode/src/chapters/53_ch15.tex")', " ")
mata: _p = strpos(_s, "version line}, ")
mata: _r = substr(_s, _p, 200)
mata: _q = strpos(_r, "*! version ")
mata: _v = substr(_r, _q, strpos(substr(_r, _q, .), "}") - 1)
mata: printf("{txt}text quotes: %s\n{txt}installed:   %s\n", _v, cat(st_local("fn"))[1])
mata: st_numscalar("vl", _p > 0 & _q > 0 & _q < 40 & strlen(_v) > 12 & strpos(cat(st_local("fn"))[1], _v) == 1)
assert vl == 1

display as result "VALIDATION PASSED: 53_ch_05__claim1"
