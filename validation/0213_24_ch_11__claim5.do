* ----------------------------------------------------------------------------
* Validation script 0213: 24_ch_11__claim5
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 300 (Chapter 6)
* Claim: text: a build that loops over a list of files gets one receipt row
* marked x3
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
ssc install mergemap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
clear
set obs 5
gen id = _n
save base.dta, replace
foreach y in 2019 2020 2021 {
    clear
    set obs 5
    gen id = _n
    gen v`y' = `y'
    save f`y'.dta, replace
}
tempname fh
file open `fh' using "loop.do", write text replace
file write `fh' "use base.dta, clear" _n
file write `fh' "foreach y in 2019 2020 2021 {" _n
file write `fh' `"    merge 1:1 id using "f\`y'.dta", nogenerate"' _n
file write `fh' "}" _n
file close `fh'
type loop.do
capture log close mmloop
log using "mmloop.log", text replace name(mmloop)

* ==================== The block as printed =========================
mergemap run loop.do

* ==================== Checks on what the text says =================
capture log close mmloop
mata: _ll = cat("mmloop.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `" x3"') > 0))
assert `_ok0'

display as result "VALIDATION PASSED: 24_ch_11__claim5"
