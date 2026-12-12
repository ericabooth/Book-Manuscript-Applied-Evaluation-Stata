* ----------------------------------------------------------------------------
* Validation script 0707: 53_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 53 (Chapter 15)
* Claim: text: capitals set the shortest abbreviation (c() for controls(), v
* for verify)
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

* ==================== The block as printed =========================
sysuse auto, clear
save data.dta, replace
file open f using ctrl.do, write replace
file write f `"global ctrl_ran "yes""' _n
file close f
clear
dsload using data.dta, c(ctrl.do) v

* ==================== Checks on what the text says =================
assert "$ctrl_ran" == "yes" & _N == 74

display as result "VALIDATION PASSED: 53_ch_01__claim1"
