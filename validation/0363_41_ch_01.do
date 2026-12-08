* ----------------------------------------------------------------------------
* Validation script 0363: 41_ch_01
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 20 (Chapter 9)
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
sysuse nlsw88, clear
* cluttered (everything on): saved as g_bad
graph hbar (mean) wage, over(occupation) ///
    ytitle("mean wage") legend(on) ///
    graphregion(color(gs14)) ///
    ylabel(, grid glcolor(gs10)) ///
    name(g_bad, replace)
* stripped (data-ink only): saved as g_good
graph hbar (mean) wage, ///
    over(occupation, sort(1) descending ///
        label(labsize(small))) ///
    bar(1, color(navy)) ///
    blabel(bar, format(%3.1f) size(small)) ///
    ytitle("") ylabel(none) ///
    yscale(off) graphregion(color(white)) ///
    name(g_good, replace)
graph combine g_bad g_good, cols(2)

* ==================== Checks on what the text says =================
graph describe g_bad
graph describe g_good
preserve
collapse (mean) wage (count) n=wage, by(occupation)
gsort -wage
list
assert occupation[1] == 2 & occupation[2] == 1
drop if missing(occupation)
gsort -wage
assert occupation[_N] == 10 & occupation[_N-1] == 7 & occupation[_N-2] == 8
restore

display as result "VALIDATION PASSED: 41_ch_01"
