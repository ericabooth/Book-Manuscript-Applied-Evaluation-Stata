* ----------------------------------------------------------------------------
* Validation script 0441: 32_ch_14__claim3
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 354 (Chapter 8)
* Claim: text: with a ledger folder (capture mkdir ledger creates one),
* saving(ledger/twins.csv) writes one row for the treated unit and one for
* each twin, with the metric, the covariates, the strata, and the caliper; the
* tm_date column loses the last digit of the year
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
net install peermatch, from("https://raw.githubusercontent.com/ericabooth/peermatch-stata-public/main/") replace force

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
capture mkdir ledger
sysuse auto, clear
peermatch mpg price weight, id(make) treated("Volvo 260") ntwins(3) saving(ledger/twins.csv)

* ==================== Checks on what the text says =================
import delimited using ledger/twins.csv, clear varnames(1)
list
assert _N == 4
confirm variable twin_rank tm_metric tm_covariates tm_strata tm_caliper tm_date
assert make == "Volvo 260" if twin_rank == 0
assert make == "Peugeot 604" if twin_rank == 1
assert make == "Linc. Versailles" if twin_rank == 2
assert make == "Audi 5000" if twin_rank == 3
assert tm_metric == "mahalanobis" & tm_covariates == "mpg price weight"
local cd "`c(current_date)'"
assert strlen("`cd'") == 11
assert strtrim(tm_date) == strtrim(substr("`cd'", 1, 10))
assert strtrim(tm_date) != strtrim("`cd'")

display as result "VALIDATION PASSED: 32_ch_14__claim3"
