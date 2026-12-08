* ----------------------------------------------------------------------------
* Validation script 0041: 12_ch_13__ex6_twice
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 376 (Chapter 2)
* Variant: Exercise 6: run the logging lines and the fragment together, twice;
* one header row and two data rows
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
* -- earlier block 12_ch_11 (12_ch02.tex:355)
local today : display %tdCY-N-D date("$S_DATE", "DMY")
capture log close mylog
log using "$output/clean_`today'.log", name(mylog) replace text
* -- earlier block 12_ch_13 (12_ch02.tex:376)
capture confirm file "$output/spine.csv"
local new = _rc                // nonzero: no spine yet
file open spine using "$output/spine.csv", write append
if `new' file write spine ///
    "date,stage,item,decision,evidence,status" _n
file write spine ///
    "`today',200_clean,duplicate ids," ///
    "kept latest per id,dedup_check.log,open" _n
file close spine

* -- setup for this block
local today : display %tdCY-N-D date("$S_DATE", "DMY")
capture log close mylog
log using "$output/clean_`today'.log", name(mylog) replace text

* ==================== The block as printed =========================
capture confirm file "$output/spine.csv"
local new = _rc                // nonzero: no spine yet
file open spine using "$output/spine.csv", write append
if `new' file write spine ///
    "date,stage,item,decision,evidence,status" _n
file write spine ///
    "`today',200_clean,duplicate ids," ///
    "kept latest per id,dedup_check.log,open" _n
file close spine

* ==================== Checks on what the text says =================
tempname f
file open `f' using "$output/spine.csv", read
file read `f' line
assert `"`line'"' == "date,stage,item,decision,evidence,status"
local nh 0
local nr 0
while r(eof) == 0 {
    if `"`line'"' == "date,stage,item,decision,evidence,status" local ++nh
    else {
        local ++nr
        assert regexm(`"`line'"', "^20[0-9][0-9]-[01][0-9]-[0-3][0-9],200_clean,duplicate ids,kept latest per id,dedup_check.log,open$")
    }
    file read `f' line
}
file close `f'
assert `nh' == 1
assert `nr' == 2

display as result "VALIDATION PASSED: 12_ch_13__ex6_twice"
