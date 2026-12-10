* ----------------------------------------------------------------------------
* Validation script 0018: 12_ch_01__claim4
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 55 (Chapter 2)
* Claim: margin: gtools installs subcommand .ado files, a Mata library, and
* compiled .plugin files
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
ssc install gtools, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
ado describe gtools

* ==================== Checks on what the text says =================
mata: st_local("nplug", strofreal(rows(dir(c("sysdir_plus") + "g", "files", "gtools*.plugin"))))
mata: st_local("nado", strofreal(rows(dir(c("sysdir_plus") + "g", "files", "g*.ado"))))
findfile lgtools.mlib
foreach c in gcollapse gegen gquantiles greshape {
    findfile `c'.ado
}
assert `nplug' >= 1 & `nado' >= 10

display as result "VALIDATION PASSED: 12_ch_01__claim4"
