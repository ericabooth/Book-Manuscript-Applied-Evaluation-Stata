* ----------------------------------------------------------------------------
* Validation script 0566: 44_ch_04
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 102 (Chapter 12)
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
ssc install webdoc, replace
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

* -- setup for this block
copy "$BOOKROOT/LaTeXBookCode/images/ch10_sparkwall.png" "$figures/ch10_sparkwall.png", replace

* ==================== The block as printed =========================
global portal "`c(pwd)'/site-portal"
capture mkdir "$portal"
capture mkdir "$portal/charts"
copy "$figures/ch10_sparkwall.png" ///
    "$portal/charts/sparkwall.png", replace
wdinit "$portal/report", replace
wputh1 Q3 Site Outcomes
wput   Enrollment and completion from the analytic file.
wdimg  "charts/sparkwall.png", ///
    caption("Weekly wage by county")
wdiframe "charts/dashboard.html", ///
    height(640)
webdoc close

* ==================== Checks on what the text says =================
capture confirm file "$portal/report.html"
assert _rc != 0
mata: st_local("d", strofreal(direxists(st_global("portal"))))
assert `d' == 1
assert "$portal" == "`c(pwd)'/site-portal"
confirm file "$portal/charts/sparkwall.png"

display as result "VALIDATION PASSED: 44_ch_04"
