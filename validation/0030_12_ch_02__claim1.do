* ----------------------------------------------------------------------------
* Validation script 0030: 12_ch_02__claim1
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 75 (Chapter 2)
* Claim: margin: ado update, update updates the package installed in PLUS, and
* leaves a PERSONAL copy and the project's stashed copy alone; adoupdate's
* help is now ado update's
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
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
local w "$VALDIR"
mkdir "`w'/src"
tempname fh
file open `fh' using "`w'/src/stata.toc", write replace
file write `fh' "v 3" _n "p zzpkg a local test package" _n
file close `fh'
file open `fh' using "`w'/src/zzpkg.pkg", write replace
file write `fh' "v 3" _n "d zzpkg: a local test package" _n "d Distribution-Date: 20260101" _n "f zzpkg.ado" _n
file close `fh'
file open `fh' using "`w'/src/zzpkg.ado", write replace
file write `fh' "program zzpkg" _n `"    display "zzpkg v1""' _n "end" _n
file close `fh'
net install zzpkg, from("`w'/src")
net set ado PERSONAL
net install zzpkg, from("`w'/src")
net set ado PLUS
capture mkdir "$root/ado"
copy "`c(sysdir_plus)'z/zzpkg.ado" "$root/ado/zzpkg.ado", replace
* the author posts version 2
file open `fh' using "`w'/src/zzpkg.pkg", write replace
file write `fh' "v 3" _n "d zzpkg: a local test package" _n "d Distribution-Date: 20260301" _n "f zzpkg.ado" _n
file close `fh'
file open `fh' using "`w'/src/zzpkg.ado", write replace
file write `fh' "program zzpkg" _n `"    display "zzpkg v2""' _n "end" _n
file close `fh'
ado update, update

* ==================== Checks on what the text says =================
mata: st_local("plus", strofreal(strpos(invtokens(cat(c("sysdir_plus") + "z/zzpkg.ado")', char(10)), "zzpkg v2") > 0))
mata: st_local("pers", strofreal(strpos(invtokens(cat(c("sysdir_personal") + "z/zzpkg.ado")', char(10)), "zzpkg v1") > 0))
mata: st_local("proj", strofreal(strpos(invtokens(cat(st_global("root") + "/ado/zzpkg.ado")', char(10)), "zzpkg v1") > 0))
assert `plus' == 1 & `pers' == 1 & `proj' == 1
* the help for the older adoupdate is now the entry for ado update
findfile adoupdate.sthlp
mata: st_local("same", strofreal(strpos(invtokens(cat(st_global("r(fn)"))', char(10)), "{bf:[R] ado update}") > 0))
assert `same' == 1

display as result "VALIDATION PASSED: 12_ch_02__claim1"
