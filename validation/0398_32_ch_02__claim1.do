* ----------------------------------------------------------------------------
* Validation script 0398: 32_ch_02__claim1
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 58 (Chapter 8)
* Claim: text: coefplot, keep(explained:) draws the plot behind the figure in
* one line, and ch08_oaxaca.do adds the styling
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
ssc install coefplot, replace
ssc install oaxaca, replace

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
* -- earlier block 32_ch_02 (32_ch08.tex:58)
sysuse nlsw88, clear
keep if inlist(race, 1, 2)      // White vs. Black
gen white  = race == 1
gen lnwage = ln(wage)
oaxaca lnwage grade ttl_exp tenure hours union, ///
    by(white) pooled detail

* ==================== The block as printed =========================
coefplot, keep(explained:)

display as result "VALIDATION PASSED: 32_ch_02__claim1"
