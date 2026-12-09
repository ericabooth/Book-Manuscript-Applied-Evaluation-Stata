* ----------------------------------------------------------------------------
* Validation script 0621: 60_ap_08__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 269 (Appendices)
* Claim: prose claim (audit 2026-12-05): text (Appendix E, Stage 4): "With
* 3,088 counties ... about 2,990 additional years of life lost per 100,000 ...
* about 55 percent"; with state fixed effects "about 2,780 YPLL per 10
* points". Validated 19.5 (2,992; 0.545; 2,782).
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
* -- earlier block 60_ap_06 (60_appendices.tex:241)
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data2024.csv" "chr_2024.csv", replace
import delimited "chr_2024.csv", clear varnames(1) ///
    case(lower) stringcols(1 2 3)
* -- earlier block 60_ap_07 (60_appendices.tex:253)
drop in 1
keep if countyfipscode != "000"
rename (prematuredeathrawvalue childreninpovertyrawvalue ///
    uninsuredrawvalue stateabbreviation) ///
    (ypll childpov unins state)
destring ypll childpov unins, replace force
replace childpov = childpov*100
replace unins = unins*100
drop if missing(ypll, childpov, unins)

* ==================== The block as printed =========================
regress ypll childpov unins
local b10 = 10*_b[childpov]
local r2 = e(r2)
local N = e(N)
areg ypll childpov unins, absorb(state)
local fe10 = 10*_b[childpov]

* ==================== Checks on what the text says =================
assert `N' == 3088
assert abs(`b10' - 2990) < 10
assert abs(`r2' - 0.55) < 0.01
assert abs(`fe10' - 2780) < 10

display as result "VALIDATION PASSED: 60_ap_08__claim1"
