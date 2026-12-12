* ----------------------------------------------------------------------------
* Validation script 0468: 41_ch_08
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 280 (Chapter 9)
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
clear
set seed 20260704
set obs 36
gen month = tm(2023m1) + _n - 1
format month %tm
gen days = 22 + rnormal(0, 1.5)          // simulated
replace days = days - 4 if _n >= 19      // step at go-live
twoway (connected days month, mcolor(navy) ///
        lcolor(navy)), ///
    xline(`=tm(2024m7)', lpattern(dash) lcolor(maroon)) ///
    text(22 `=tm(2024m7)' "new intake process", ///
        placement(e) margin(l=1) size(small) color(maroon)) ///
    ytitle("Avg. days to placement")

* ==================== Checks on what the text says =================
graph describe Graph
assert _N == 36
quietly summarize days if _n < 19
local pre = r(mean)
quietly summarize days if _n >= 19
local post = r(mean)
assert abs(`pre' - 22.5) < 0.05 & abs(`post' - 18.2) < 0.05
assert abs(round(`post', .1) - round(`pre', .1) + 4.3) < 1e-6
assert month[19] == tm(2024m7)
summarize days if _n < 19
summarize days if _n >= 19

display as result "VALIDATION PASSED: 41_ch_08"
