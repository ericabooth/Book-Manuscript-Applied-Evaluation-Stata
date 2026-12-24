* ----------------------------------------------------------------------------
* Validation script 0564: 44_ch_03__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 80 (Chapter 12)
* Claim: text: save the block as quickstart.do and build it with webdoc2
* quickstart.do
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
copy "$VALDIR/0564_44_ch_03__claim1.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "quickstart.do", replace
webdoc2 quickstart.do

* ==================== Checks on what the text says =================
confirm file quickstart.html
mata: L = cat("quickstart.html")
mata: st_local("n", strofreal(sum(strpos(L, "Number of obs") :> 0)))
mata: st_local("c", strofreal(sum(strpos(L, "collapse") :> 0)))
display "`n' `c'"
assert `n' == 2 & `c' > 0
mata: st_local("bs", strofreal(sum(strpos(L, `"href="https://cdn.jsdelivr.net/npm/bootstrap@"') :> 0)))
mata: st_local("ft", strofreal(sum(strpos(L, "https://fonts.googleapis.com") :> 0)))
display "`bs' `ft'"
assert `bs' > 0 & `ft' > 0

display as result "VALIDATION PASSED: 44_ch_03__claim1"
