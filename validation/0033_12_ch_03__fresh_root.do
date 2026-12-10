* ----------------------------------------------------------------------------
* Validation script 0033: 12_ch_03__fresh_root
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 118 (Chapter 2)
* Variant: text: in a new project folder the control file makes raw, clean,
* output, and figures under $root, pins version 18, turns varabbrev off, and
* sets the stcolor scheme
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'The file declares version 18 and sets the stcolor scheme, which Stata 18 introduced. On Stata 16 or 17, change the version number to your relea"
    exit
}

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
if c(stata_version) < 18 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": the file declares version 18 and sets the stcolor scheme, which Stata 18 introduced"
    exit
}
mkdir "$VALDIR/proj"

* ==================== The block as printed =========================
clear all
version 18            // pin the language version
set more off
set varabbrev off     // abbreviations hide bugs

* THE ONE PLACE YOU EDIT: your project folder.
global root "$VALDIR/proj"

* Derived from root; you never touch these.
global raw     "$root/raw"       // untouched downloads
global clean   "$root/clean"     // analysis-ready data
global code    "$root/code"      // the do-files
global output  "$root/output"    // logs and tables
global figures "$root/figures"   // exported graphs
mata: st_local("ok", strofreal(direxists("$root")))
if !`ok' {                        // fail here, not three do-files later
    display as error "root does not exist: $root"
    exit 601
}
foreach f in raw clean output figures {
    capture mkdir "${`f'}"       // safe to rerun
}
set scheme stcolor    // one graphics style project-wide

* ==================== Checks on what the text says =================
assert "$root" == "$VALDIR/proj"
foreach f in raw clean output figures {
    mata: st_local("ok", strofreal(direxists(st_global("root") + "/`f'")))
    assert `ok'
}
assert "$code" == "$root/code"
assert c(version) == 18 & c(varabbrev) == "off" & c(scheme) == "stcolor"
* safe to rerun
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

display as result "VALIDATION PASSED: 12_ch_03__fresh_root"
