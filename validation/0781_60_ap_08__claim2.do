* ----------------------------------------------------------------------------
* Validation script 0781: 60_ap_08__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 268 (Appendices)
* Claim: prose claim (audit 2026-12-05): Figure E caption: "Counties in the 30
* percent bin average about 12,900 YPLL, roughly double the 6,800 in the 10
* percent bin ... The two highest bins contain only 30 and 11 counties".
* Validated 19.5 (12,945; 6,826).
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
* -- earlier block 60_ap_06 (60_appendices.tex:240)
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data2024.csv" "chr_2024.csv", replace
import delimited "chr_2024.csv", clear varnames(1) ///
    case(lower) stringcols(1 2 3)
* -- earlier block 60_ap_07 (60_appendices.tex:252)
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
preserve
gen povbin = round(childpov/5)*5
collapse (mean) ypll (count) n=ypll, by(povbin)
drop if n < 10
summarize ypll if povbin == 30, meanonly
local m30 = r(mean)
summarize ypll if povbin == 10, meanonly
local m10 = r(mean)
gsort -povbin
local n1 = n[1]
local n2 = n[2]
restore

* ==================== Checks on what the text says =================
assert abs(`m30' - 12900) < 50
assert abs(`m10' - 6800) < 50
assert `n2' == 30 & `n1' == 11

display as result "VALIDATION PASSED: 60_ap_08__claim2"
