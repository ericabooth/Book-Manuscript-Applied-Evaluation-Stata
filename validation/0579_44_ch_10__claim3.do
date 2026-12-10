* ----------------------------------------------------------------------------
* Validation script 0579: 44_ch_10__claim3
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 260 (Chapter 12)
* Claim: margin: truepdf receipt note; pdf uses window.print() and loads
* nothing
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
net install dashboardbuilder, from("https://raw.githubusercontent.com/ericabooth/dashboardbuilder-stata-public/main/") replace force
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace force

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
collapse (mean) price, by(foreign)
dashboardbuilder init , title("t")
dashboardbuilder panel table , title("p")
capture mkdir "dashboards"
log using rcpt.log, text replace name(rc)
dashboardbuilder build using "dashboards/t1.html", replace truepdf noopen
log close rc
dashboardbuilder build using "dashboards/t2.html", replace pdf noopen

* ==================== Checks on what the text says =================
mata: st_local("n", strofreal(sum(strpos(cat("rcpt.log"), "loads a JS library from a CDN") :> 0)))
display "receipt CDN note lines: `n'"
assert `n' > 0
mata: L = cat("dashboards/t2.html")
mata: st_local("p", strofreal(sum(strpos(L, "window.print()") :> 0)))
mata: st_local("x", strofreal(sum(strpos(L, `"<script src="http"') :> 0)))
display "print button `p' external scripts `x'"
assert `p' > 0 & `x' == 0

display as result "VALIDATION PASSED: 44_ch_10__claim3"
