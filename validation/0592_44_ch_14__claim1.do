* ----------------------------------------------------------------------------
* Validation script 0592: 44_ch_14__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 522 (Chapter 12)
* Claim: text: ch12_portal.do stores the charts path in the global charts and
* creates it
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
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
global portal "`c(pwd)'/site-portal"
capture mkdir "$portal"
global charts "$portal/charts"
capture mkdir "$charts"

* ==================== Checks on what the text says =================
mata: st_local("d", strofreal(direxists(st_global("charts"))))
assert `d' == 1

display as result "VALIDATION PASSED: 44_ch_14__claim1"
