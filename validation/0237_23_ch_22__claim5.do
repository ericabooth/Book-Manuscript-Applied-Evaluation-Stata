* ----------------------------------------------------------------------------
* Validation script 0237: 23_ch_22__claim5
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 576 (Chapter 5)
* Claim: text: the demo crosswalk comes from the package's own test file (read
* from GitHub when the script runs), and ch05_demo_inputs.do repeats that data
* step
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace force
ssc install datadictionary, replace
ssc install srctag, replace
ssc install surveymap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* -- setup for this block
do "$BOOKROOT/code/ch05_demo_inputs.do"

* ==================== The block as printed =========================
copy "https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/test_cxchangelog.do" "pkgtest.do", replace
* the data step, read from the file as it is now
mata: _L = cat("pkgtest.do")
mata: _i = select(1::rows(_L), regexm(_L, "^clear$"))
mata: st_numscalar("_zz_ok", rows(_i) > 0)
assert _zz_ok == 1
mata: _i = _i[1]
mata: _j = select(1::rows(_L), regexm(_L, "^restore$"))
mata: _j = select(_j, _j :>= _i)
mata: st_numscalar("_zz_ok", rows(_j) > 0)
assert _zz_ok == 1
mata: _j = _j[1]
capture erase live_part.do
mata: _fh = fopen("live_part.do", "w")
mata: for (_k = _i; _k <= _j; _k++) fput(_fh, _L[_k])
mata: fclose(_fh)
capture mkdir tb
global cxtest "tb"
do live_part.do
foreach f in crosswalk_w3 crosswalk_prior {
    import excel using "tb/`f'.xlsx", firstrow clear allstring
    tempfile t
    save "`t'"
    import excel using "`f'.xlsx", firstrow clear allstring
    cf _all using "`t'", all
}

display as result "VALIDATION PASSED: 23_ch_22__claim5"
