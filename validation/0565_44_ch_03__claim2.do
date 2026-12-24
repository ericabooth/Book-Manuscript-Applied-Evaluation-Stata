* ----------------------------------------------------------------------------
* Validation script 0565: 44_ch_03__claim2
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 80 (Chapter 12)
* Claim: text: one regression shows in the open and the second sits in one
* collapsed click-to-view panel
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
* -- earlier block 44_ch_03 (44_ch12.tex:80)
wdinit quickstart, replace
wputh1 Quickstart
wput   Generated from a 14-line do-file by webdoc2.
wputh2 Run a regression and show it inline
wd
sysuse auto, clear
regress price mpg weight
wdclose
wputh2 A second regression, collapsed by default
button
sysuse auto, clear
regress price mpg weight foreign
buttonclose
webdoc close

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0565_44_ch_03__claim2.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "quickstart.do", replace
webdoc2 quickstart.do

* ==================== Checks on what the text says =================
mata: _s = invtokens(cat("quickstart.html")', char(10))
mata: _c = `"class="accordion-collapse collapse""'
mata: st_local("nc", strofreal((strlen(_s) - strlen(subinstr(_s, _c, "", .))) / strlen(_c)))
mata: st_local("cv", strofreal((strlen(_s) - strlen(subinstr(_s, "Click to view code", "", .))) / 18))
mata: _p = strpos(_s, _c); _n1 = strpos(_s, "Number of obs")
mata: _n2 = _n1 + strpos(substr(_s, _n1 + 1, .), "Number of obs")
mata: st_local("ord", strofreal(_n1 > 0 & _n1 < _p & _p < _n2))
mata: st_local("cl", strofreal(strpos(_s, `"aria-expanded="false""') > 0))
display "collapse panels `nc', click-to-view labels `cv', open-then-collapsed order `ord', closed `cl'"
assert `nc' == 1 & `cv' == 1 & `ord' == 1 & `cl' == 1

display as result "VALIDATION PASSED: 44_ch_03__claim2"
