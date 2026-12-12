* ----------------------------------------------------------------------------
* Validation script 0566: 44_ch_07
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 166 (Chapter 12)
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
summarize price, meanonly
local p = round(r(mean))
summarize mpg, meanonly
local m = round(r(mean), .1)
collapse (mean) price mpg ///
    (count) n=price, by(foreign)

statashiny, title("Auto Outcomes") replace
statashiny meanprice, output(val) ///
    label("Mean price") prefix("$")
statashiny meanmpg, output(val) ///
    label("Mean mpg")
statashiny tbl, output(table) ///
    label("Means by origin") vars(foreign price mpg n)
statashiny mpgcut, input(num) label("MPG cutoff") ///
    val(20) min(10) max(40) step(1)
statashiny, calc( ///
    "document.getElementById('meanprice').innerHTML = `p';")
statashiny, calc( ///
    "document.getElementById('meanmpg').innerHTML = `m';")
statashiny, build ///
    export("dashboard.html")

* ==================== Checks on what the text says =================
* audit 2026-12-09: the price card carries the dollar prefix, the mpg card none
mata: _L = cat("dashboard.html")
mata: st_local("_pp", strofreal(sum(strpos(_L, `">"' + char(36) + `"<span id="meanprice">"') :> 0)))
mata: st_local("_pm", strofreal(sum(strpos(_L, `"text-primary"><span id="meanmpg">"') :> 0)))
display "prefixed price card `_pp', bare mpg card `_pm'"
assert `_pp' > 0 & `_pm' > 0

assert `p' == 6165
assert abs(`m' - 21.3) < 1e-9
confirm file dashboard.html
mata: L = cat("dashboard.html")
mata: st_local("a", strofreal(sum(strpos(L, "innerHTML = 6165;") :> 0)))
mata: st_local("b", strofreal(sum(strpos(L, "innerHTML = 21.3;") :> 0)))
display "`a' `b'"
assert `a' > 0 & `b' > 0

display as result "VALIDATION PASSED: 44_ch_07"
