* ----------------------------------------------------------------------------
* Validation script 0072: 12_ch_14
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 455 (Chapter 2)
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
ssc install gtools, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
clear
set obs 8
gen byte eng  = 1 + mod(_n+1, 2)      // odd rows native, even gtools
gen byte task = ceil(_n/2)
gen sec = .
replace sec = 0.1*_n
label define eng 1 "native" 2 "gtools"
label values eng eng
label define task 1 "collapse, 38 groups"       ///
                  2 "collapse, 200,000 groups"  ///
                  3 "egen mean, 38 groups"      ///
                  4 "egen mean, 200,000 groups"
label values task task

* ==================== The block as printed =========================
* one row per timing: sec, with eng (native/gtools)
* and task (which operation) labeled just above
graph hbar (asis) sec, ///
    over(eng, label(labsize(small))) ///
    over(task, label(labsize(small))) asyvars ///
    bar(1, color(navy)) bar(2, color(maroon)) ///
    blabel(bar, format(%9.2f) size(small)) ///
    legend(rows(1) size(small) region(lstyle(none))) ///
    ytitle("Seconds per run (mean of 5)", size(small)) ///
    title("Native vs. gtools on 2 million rows", ///
        size(medium)) ///
    graphregion(margin(l=2 r=6)) ysize(4.2) xsize(7.2)
graph export "$figures/ch02_benchmark.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch02_benchmark.png"

display as result "VALIDATION PASSED: 12_ch_14"
