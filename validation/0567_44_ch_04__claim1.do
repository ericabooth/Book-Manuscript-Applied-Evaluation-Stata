* ----------------------------------------------------------------------------
* Validation script 0567: 44_ch_04__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 102 (Chapter 12)
* Claim: build the embed example with webdoc2; paths stay relative to the
* portal folder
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
* -- earlier block 44_ch_04 (44_ch12.tex:102)
copy "$BOOKROOT/LaTeXBookCode/images/ch10_sparkwall.png" "$figures/ch10_sparkwall.png", replace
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

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0567_44_ch_04__claim1.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "portal_report.do", replace
webdoc2 portal_report.do

* ==================== Checks on what the text says =================
confirm file "$portal/report.html"
mata: L = cat(st_global("portal") + "/report.html")
mata: st_local("i", strofreal(sum(strpos(L, `"src="charts/sparkwall.png""') :> 0)))
mata: st_local("f", strofreal(sum(strpos(L, `"src="charts/dashboard.html""') :> 0)))
display "`i' `f'"
assert `i' > 0 & `f' > 0
confirm file "$portal/charts/sparkwall.png"

display as result "VALIDATION PASSED: 44_ch_04__claim1"
