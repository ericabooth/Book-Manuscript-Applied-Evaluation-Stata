* ----------------------------------------------------------------------------
* Validation script 0564: 44_ch_06
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 149 (Chapter 12)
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
ssc install statashiny, replace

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
collapse (mean) price mpg weight length ///
    (count) n=price, by(foreign)

statashiny, title("Auto Summary Table") replace
statashiny autotab, output(table) ///
    label("Descriptives by Origin") ///
    vars(foreign price mpg weight length n)
statashiny, build export("dashboard.html")

* ==================== Checks on what the text says =================
assert _N == 2
confirm file dashboard.html
mata: L = cat("dashboard.html")
mata: st_local("t", strofreal(sum(strpos(L, "Descriptives by Origin") :> 0)))
assert `t' > 0
local libs 0
foreach u in cdn.jsdelivr.net/npm/bootstrap code.jquery.com/jquery cdn.datatables.net cdn.jsdelivr.net/npm/chart.js {
    mata: st_local("h", strofreal(sum(strpos(L, "https://`u'") :> 0)))
    display "`u': `h'"
    assert `h' > 0
}
mata: st_local("d", strofreal(sum(strpos(L, "Domestic") :> 0) + sum(strpos(L, "Foreign") :> 0)))
assert `d' > 0

display as result "VALIDATION PASSED: 44_ch_06"
