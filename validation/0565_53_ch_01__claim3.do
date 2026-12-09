* ----------------------------------------------------------------------------
* Validation script 0565: 53_ch_01__claim3
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 53 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L70): "type which dsload to see
* which copy ... A program already loaded in memory also keeps running
* unchanged after you edit its ado-file. Drop the program from memory (program
* drop dsload)". Relies on blk/00.do being the 53_ch_01 block. Validated 19.5.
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
* -- earlier block 53_ch_01 (53_ch15.tex:53)
*! dsload 1.0.0  load project controls + verify paths
program define dsload
    version 16
    syntax using/, [Controls(string) Verify]
    // `using' contains the data path; `controls'
    // the settings file; `verify' is a flag.
    confirm file `"`using'"'
    if "`controls'" != "" run `"`controls'"'
    use `"`using'"', clear
    if "`verify'" != "" assert _N > 0
end

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0565_53_ch_01__claim3.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
capture program drop dsload
capture mkdir myado
copy "$VALDIR/blk/00.do" "myado/dsload.ado", replace
adopath + "$VALDIR/myado"
sysuse auto, clear
save data.dta, replace
clear
dsload using data.dta, verify
which dsload
file open f using "myado/dsload.ado", write replace
file write f "program define dsload" _n "    syntax using/, [Controls(string) Verify]" _n
file write f "    global draft new" _n "end" _n
file close f
global draft old
clear
dsload using data.dta
local still_old = ("$draft" == "old") & (_N == 74)
program drop dsload
dsload using data.dta
local now_new = ("$draft" == "new")
adopath - "$VALDIR/myado"

* ==================== Checks on what the text says =================
assert `still_old' == 1
assert `now_new' == 1

display as result "VALIDATION PASSED: 53_ch_01__claim3"
