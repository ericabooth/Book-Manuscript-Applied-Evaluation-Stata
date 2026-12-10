* ----------------------------------------------------------------------------
* Validation script 0460: 41_ch_05
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 168 (Chapter 9)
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
statplot wage, over(occupation) ci sort descending ///
    wrap(14) ///
    xtitle("mean hourly wage (1988 dollars)")
graph export "$figures/ch09_statplot.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
preserve
capture noisily {
statplot wage, over(occupation) ci sort descending wrap(14) frame(zzci)
frame zzci {
    assert _N == 13 & occupation[1] == 2 & occupation[_N] == 10
    quietly count if occupation == 12 & N == 2 & abs(lo - 3.58) < .005 & abs(hi - 9.20) < .005
    assert r(N) == 1
    quietly count if occupation == 9 & N == 1 & missing(lo) & missing(hi)
    assert r(N) == 1
    quietly count if !missing(lo) & !missing(hi)
    assert r(N) == 12
}
frame drop zzci
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
confirm file "$figures/ch09_statplot.png"
quietly levelsof occupation
assert r(r) == 13
quietly summarize wage if occupation == 2
assert abs(r(mean) - 10.90) < 0.005
quietly summarize wage if occupation == 1
assert abs(r(mean) - 10.72) < 0.005
quietly summarize wage if occupation == 10
assert abs(r(mean) - 3.08) < 0.005
quietly ci means wage if occupation == 12
assert r(N) == 2
assert abs(r(lb) - 3.58) < 0.005 & abs(r(ub) - 9.20) < 0.005
quietly count if occupation == 9 & !missing(wage)
assert r(N) == 1
preserve
collapse (mean) wage, by(occupation)
summarize wage
assert abs(r(max)/r(min) - 3.5) < 0.1
restore

display as result "VALIDATION PASSED: 41_ch_05"
