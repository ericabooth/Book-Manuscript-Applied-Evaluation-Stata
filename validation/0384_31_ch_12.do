* ----------------------------------------------------------------------------
* Validation script 0384: 31_ch_12
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 333 (Chapter 7)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
power twomeans 50 (52 53 54), sd(10) n(100(20)500) ///
    graph(ydimension(power) xdimension(N)          ///
        yline(0.8, lpattern(dash))                 ///
        xline(300, lcolor(cranberry) lpattern(shortdash)))

* ==================== Checks on what the text says =================
graph describe Graph
graph export "_pw.svg", replace
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_pw.svg")', " "), `"Power (1-"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_pw.svg")', " "), `"Total sample size (N)"') > 0))
assert `_fh'

display as result "VALIDATION PASSED: 31_ch_12"
