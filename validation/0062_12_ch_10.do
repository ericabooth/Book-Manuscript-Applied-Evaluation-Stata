* ----------------------------------------------------------------------------
* Validation script 0062: 12_ch_10
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 321 (Chapter 2)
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
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
ssc install webdoc
local gh "https://raw.githubusercontent.com/ericabooth"
net install webdoc2, from("`gh'/webdoc2-stata-public/main/") replace
net get     webdoc2, from("`gh'/webdoc2-stata-public/main/") replace

* ==================== Checks on what the text says =================
* check (audit 2026-12-09): net get left header.html in the current folder,
* and net install did not put it in PLUS
confirm file "header.html"
mata: st_local("inplus", strofreal(fileexists(c("sysdir_plus") + "h/header.html") | fileexists(c("sysdir_plus") + "header.html")))
assert `inplus' == 0
which webdoc
which webdoc2

display as result "VALIDATION PASSED: 12_ch_10"
