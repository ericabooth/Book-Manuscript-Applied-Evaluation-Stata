* ----------------------------------------------------------------------------
* Validation script 0366: 41_ch_03
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 128 (Chapter 9)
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
* -- earlier block 41_ch_02 (41_ch09.tex:105)
sysuse nlsw88, clear
statplot union married never_married collgrad ///
    south smsa c_city, ///
    percent sort descending wrap(12) ///
    ytitle("percent of respondents")
graph export "$figures/ch09_statplot2.png", ///
    replace width(2400)

* ==================== The block as printed =========================
statplot married never_married south smsa c_city ///
    union collgrad, percent wrap(12) ///
    headings(married = "{bf:Family}" ///
             south = "{bf:Location}" ///
             union = "{bf:Work and education}") ///
    xtitle("percent of respondents") frame(snapshot)

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* statplot r(): all 2,246 women, seven bars, plotted in the typed (template) order
local n = r(N)
local nv = r(N_vars)
local vl `"`r(varlist)'"'
* drawn with twoway (the headings path): 7 bars + 3 heading rows = 10 category positions, and xtitle() reaches the value axis
graph describe Graph
assert "`r(family)'" == "twoway"
assert strpos(`"`r(command)'"', "ylabel(1 2 3 4 5 6 7 8 9 10,") > 0
assert strpos(`"`r(command)'"', `"xtitle("percent of respondents")"') > 0
assert `n' == 2246 & `nv' == 7
assert "`vl'" == "married never_married south smsa c_city union collgrad"
* the frame: one row per bar, no heading rows, each value 100 times the indicator mean over its own nonmissing cases
frame snapshot: assert _N == 7 & c(k) == 2
local i 0
foreach v in married never_married south smsa c_city union collgrad {
    local ++i
    quietly summarize `v'
    local m = 100*r(mean)
    frame snapshot: assert variable[`i'] == "`v'" & abs(mean[`i'] - `m') < 0.001
}
* prose claim (R2-E5, 2026-12-08): Text: "Stata draws the graph, three bold section rows included, and builds the frame silently"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
frame snapshot: describe
frame snapshot: assert _N == 7
graph describe Graph

display as result "VALIDATION PASSED: 41_ch_03"
