* ----------------------------------------------------------------------------
* Validation script 0456: 41_ch_02
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 104 (Chapter 9)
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
ssc install statplot, replace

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
sysuse nlsw88, clear
statplot union married never_married collgrad ///
    south smsa c_city, ///
    percent sort descending wrap(12) ///
    ytitle("percent of respondents")
graph export "$figures/ch09_statplot2.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch09_statplot2.png"
assert _N == 2246
quietly summarize smsa
assert abs(100*r(mean) - 70) < 0.5
quietly summarize married
assert abs(100*r(mean) - 64) < 0.5
quietly summarize south
assert abs(100*r(mean) - 42) < 0.5
quietly summarize never_married
assert abs(100*r(mean) - 10) < 0.5
quietly summarize union
assert r(N) == 1878
foreach v in union married never_married collgrad south smsa c_city {
    quietly summarize `v'
    local m_`v' = r(mean)
}
foreach v in union married never_married collgrad south c_city {
    assert `m_smsa' > `m_`v''
}
foreach v in union married collgrad south smsa c_city {
    assert `m_never_married' < `m_`v''
}
local l : variable label c_city
display `"[`l']"'
if c(stata_version) < 17 assert `"`l'"' == "lives in central city"
else assert `"`l'"' == "Lives in a central city"

display as result "VALIDATION PASSED: 41_ch_02"
