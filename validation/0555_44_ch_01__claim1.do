* ----------------------------------------------------------------------------
* Validation script 0555: 44_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 24 (Chapter 12)
* Claim: margin: official dyndoc turns Markdown with Stata code into HTML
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
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
file open f using "dd.txt", write replace
file write f "# Auto" _n _n "<<dd_do>>" _n "sysuse auto, clear" _n "summarize price" _n "<</dd_do>>" _n
file close f
dyndoc dd.txt, saving(dd.html) replace

* ==================== Checks on what the text says =================
confirm file dd.html
mata: st_local("n", strofreal(sum(strpos(cat("dd.html"), "Obs") :> 0)))
display "`n'"
assert `n' > 0

display as result "VALIDATION PASSED: 44_ch_01__claim1"
