* ----------------------------------------------------------------------------
* Validation script 0207: 23_ch_11__live_dofile
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 298 (Chapter 5)
* Variant: text: the 400 responses with a dozen planted straight-liners are
* built in ch05_monitoring.do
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
net install undummy, from("https://raw.githubusercontent.com/ericabooth/undummy-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* -- setup for this block
* the data step, read from the file as it is now
mata: _L = cat("$BOOKROOT/code/ch05_monitoring.do")
mata: _i = select(1::rows(_L), regexm(_L, "^\* \([a-z]\) Careless-responding screen"))
mata: st_numscalar("_zz_ok", rows(_i) > 0)
assert _zz_ok == 1
mata: _i = _i[1]
mata: _j = select(1::rows(_L), regexm(_L, "^replace duration_sec = round\(rgamma\(3, 16\)\)"))
mata: _j = select(_j, _j :>= _i)
mata: st_numscalar("_zz_ok", rows(_j) > 0)
assert _zz_ok == 1
mata: _j = _j[1]
capture erase live_part.do
mata: _fh = fopen("live_part.do", "w")
mata: for (_k = _i; _k <= _j; _k++) fput(_fh, _L[_k])
mata: fclose(_fh)
do live_part.do

* ==================== The block as printed =========================
egen rowsd_raw = rowsd(q1 q2 q3 q4 q5)  // raw form, before reverse-coding
gen byte flag = rowsd_raw==0 | duration_sec < 90
count if flag

* ==================== Checks on what the text says =================
assert _N == 400
count if rowsd_raw == 0
assert r(N) == 14
count if rowsd_raw == 0 & _n > 12
assert r(N) == 2
count if flag
assert r(N) == 16
count if duration_sec < 90 & _n <= 12
assert r(N) == 12
count if duration_sec < 90 & _n > 12
assert r(N) == 2
count if duration_sec < 90 & rowsd_raw == 0 & _n > 12
assert r(N) == 0
summarize duration_sec if _n <= 12, detail
assert r(p50) == 54.5
summarize duration_sec if _n > 12, detail
assert r(p50) == 293.5
preserve
gen q5r = 6 - q5
egen scale = rowmean(q1 q2 q3 q4 q5r)
summarize scale, meanonly
assert abs(r(mean) - (3.17)) <= .005
summarize scale if !flag, meanonly
assert abs(r(mean) - (3.16)) <= .005
restore

display as result "VALIDATION PASSED: 23_ch_11__live_dofile"
