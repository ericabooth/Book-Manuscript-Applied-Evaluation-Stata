* ----------------------------------------------------------------------------
* Validation script 0029: 12_ch_02
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 75 (Chapter 2)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
adopath ++ "$root/ado"   // project ados win first

* ==================== Checks on what the text says =================
preserve
capture noisily {
assert inrange(strpos(c(adopath), "$root/ado"), 1, 3) & strpos(c(adopath), "$root/ado") < strpos(c(adopath), "BASE")
* prose claim (audit 2026-12-05): Text: project ado folder searched before BASE
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
* check (audit 2026-12-09): a command in both places runs from the project
* folder; a command only in PLUS is still found
capture mkdir "$root/ado"
capture mkdir "`c(sysdir_plus)'z"
tempname fh
file open `fh' using "$root/ado/zzboth.ado", write replace
file write `fh' "program zzboth" _n `"    global zzfrom "project""' _n "end" _n
file close `fh'
file open `fh' using "`c(sysdir_plus)'z/zzboth.ado", write replace
file write `fh' "program zzboth" _n `"    global zzfrom "plus""' _n "end" _n
file close `fh'
file open `fh' using "`c(sysdir_plus)'z/zzplusonly.ado", write replace
file write `fh' "program zzplusonly" _n `"    global zzplus "found""' _n "end" _n
file close `fh'
discard
zzboth
assert "$zzfrom" == "project"
zzplusonly
assert "$zzplus" == "found"
assert strpos(c(adopath), "PLUS") > strpos(c(adopath), "$root/ado")

display as result "VALIDATION PASSED: 12_ch_02"
