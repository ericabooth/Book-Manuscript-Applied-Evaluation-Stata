* ----------------------------------------------------------------------------
* Validation script 0040: 12_ch_04__run_all_on
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 152 (Chapter 2)
* Variant: text: with the switch at 1, the block runs every stage, in order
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

* -- setup for this block
global code "$VALDIR/code"
capture mkdir "$code"
global ran ""
foreach s in 100_ingest 200_clean 300_analyze {
    file open fh using "$code/`s'.do", write replace
    file write fh `"global ran "\$ran `s'""' _n
    file close fh
}

* ==================== The block as printed =========================
local run_all 1     // flip to 1 to rebuild everything
if `run_all' {
    do "$code/100_ingest.do"
    do "$code/200_clean.do"
    do "$code/300_analyze.do"
    * ...on through 600_report, in order...
}

* ==================== Checks on what the text says =================
assert strtrim("$ran") == "100_ingest 200_clean 300_analyze"

display as result "VALIDATION PASSED: 12_ch_04__run_all_on"
