* ----------------------------------------------------------------------------
* Validation script 0783: 60_ap_09
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 296 (Appendices)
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
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- earlier block 60_ap_06 (60_appendices.tex:243)
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
copy "`site'/`path'/analytic_data2024.csv" "chr_2024.csv", replace
import delimited "chr_2024.csv", clear varnames(1) ///
    case(lower) stringcols(1 2 3)
* -- earlier block 60_ap_07 (60_appendices.tex:255)
drop in 1
keep if countyfipscode != "000"
rename (prematuredeathrawvalue childreninpovertyrawvalue ///
    uninsuredrawvalue stateabbreviation) ///
    (ypll childpov unins state)
destring ypll childpov unins, replace force
replace childpov = childpov*100
replace unins = unins*100
drop if missing(ypll, childpov, unins)
* -- earlier block 60_ap_08 (60_appendices.tex:271)
count
assert r(N) > 2900 & r(N) < 3200
assert ypll > 0 & ypll < 50000
assert childpov >= 0 & childpov <= 100

* ==================== The block as printed =========================
destring populationrawvalue, gen(popn) force
gen double lpop = ln(popn)
peerpick childpov unins lpop, id(digitfipscode) focal(48479) ///
    name(name) strata(state) k(10) outcome(ypll)
peerpick spec, k(5 10 15) distance(all) dropone
peerpick stability

* ==================== Checks on what the text says =================
summarize unins if digitfipscode == "48479", meanonly
local u = r(mean)
count if state == "TX" & popn > 100000 & unins > `u'
assert r(N) == 2
count if state == "TX" & popn > 100000 & unins > `u' & inlist(digitfipscode, "48061", "48215")
assert r(N) == 2

display as result "VALIDATION PASSED: 60_ap_09"
