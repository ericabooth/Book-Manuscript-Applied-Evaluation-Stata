* ----------------------------------------------------------------------------
* Validation script 0448: 44_ch_08
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 208 (Chapter 12)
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
net install dashboardbuilder, from("https://raw.githubusercontent.com/ericabooth/dashboardbuilder-stata-public/main/") replace force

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
local gh "https://raw.githubusercontent.com/ericabooth"
net install dashboardbuilder, ///
    from("`gh'/dashboardbuilder-stata-public/main/") ///
    replace force

* ==================== Checks on what the text says =================
preserve
capture noisily {
* the block installs dashboardbuilder, help file included, into this run's own new package folder
foreach f in dashboardbuilder.ado dashboardbuilder.sthlp {
    findfile `f'
    assert strpos(`"`r(fn)'"', `"$VALDIR"') == 1
}
* the version the text names
findfile dashboardbuilder.ado
tempname fh
file open `fh' using `"`r(fn)'"', read text
file read `fh' line
file close `fh'
assert strpos(`"`macval(line)'"', "version 1.3.5") > 0
* prose claim (R2-E5, 2026-12-08): Text: version 1.3.5, which installs from our GitHub repository
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 44_ch_08"
