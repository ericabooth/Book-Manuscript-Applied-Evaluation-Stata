* ----------------------------------------------------------------------------
* Validation script 0599: 44_ch_12__claim3
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 418 (Chapter 12)
* Claim: text: the footer stamp carries the version and the build date from
* $S_DATE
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
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace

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
* -- earlier block 44_ch_12 (44_ch12.tex:418)
* set once per delivery, at the top of the build:
global version "v1.3"

* stamp the report footer at build time:
webdoc put <hr>
webdoc put Version $version, built $S_DATE.
webdoc put Rebuild: git checkout $version, then
webdoc put webdoc2 600_report.do.

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0599_44_ch_12__claim3.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "stamp.do", replace
webdoc do stamp.do

* ==================== Checks on what the text says =================
local _sd "$S_DATE"
confirm file stamp.html
mata: _s = invtokens(cat("stamp.html")', char(10))
mata: st_local("v", strofreal(strpos(_s, "Version v1.3, built " + st_local("_sd") + ".") > 0))
mata: st_local("g", strofreal(strpos(_s, "Rebuild: git checkout v1.3, then") > 0 & strpos(_s, "run 600_report.do.") > 0))
display "dated stamp `v', rebuild line `g'"
assert `v' == 1 & `g' == 1

display as result "VALIDATION PASSED: 44_ch_12__claim3"
