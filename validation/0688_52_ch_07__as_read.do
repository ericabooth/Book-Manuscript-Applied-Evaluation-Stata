* ----------------------------------------------------------------------------
* Validation script 0688: 52_ch_07__as_read
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 176 (Chapter 14)
* Variant: reading order: the figure block (with its preserve/restore) runs
* first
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
* -- earlier block 52_ch_01 (52_ch14.tex:69)
sysuse nlsw88, clear
egen cell = group(race married collgrad ///
    industry), missing
bysort cell: gen k = _N
label var k "people sharing this quasi-id cell"
* -- earlier block 52_ch_06 (52_ch14.tex:145)
preserve
    bysort cell: keep if _n==1
    gen kplot = min(k, 30)  // pool cells of 30+ at the right
    histogram kplot, discrete frequency ///
        xtitle("Cell size k")
restore

* ==================== The block as printed =========================
recode industry (1/4=1 "Goods") ///
    (5/11=2 "Services") (12=3 "Public"), ///
    gen(ind3)
egen cell3 = group(race married collgrad ind3), ///
    missing
bysort cell3: gen k3 = _N
count if k3==1

* ==================== Checks on what the text says =================
assert r(N) == 3
quietly tabulate cell3
assert r(r) == 39
assert _N == 2246

display as result "VALIDATION PASSED: 52_ch_07__as_read"
