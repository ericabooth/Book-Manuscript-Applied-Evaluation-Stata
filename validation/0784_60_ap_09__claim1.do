* ----------------------------------------------------------------------------
* Validation script 0784: 60_ap_09__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 296 (Appendices)
* Claim: text: Webb 8,126, peers 10,018, gap about 1,900, 95% CI -3,341 to
* -442, peers incl. Cameron, Hidalgo, El Paso, Starr, Maverick; peers match on
* poverty and size, fall short on uninsured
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

* -- setup for this block
    destring populationrawvalue, gen(popn) force
    gen double lpop = ln(popn)

* ==================== The block as printed =========================
peerpick childpov unins lpop, id(digitfipscode) focal(48479) ///
    name(name) strata(state) k(10) outcome(ypll)

* ==================== Checks on what the text says =================
assert round(r(focal_y)) == 8126
assert round(r(peer_y)) == 10018
assert abs(r(gap) + 1900) < 50
assert round(r(lb)) == -3341 & round(r(ub)) == -442
foreach f in 48061 48215 48141 48427 48323 {
    assert strpos(`"`r(peers)'"', "`f'") > 0
}
foreach v in childpov unins lpop {
    summarize `v' if digitfipscode == "48479", meanonly
    local f_`v' = r(mean)
    summarize `v' if pp_peer == 1, meanonly
    local p_`v' = r(mean)
    summarize `v' if state == "TX"
    local d_`v' = (`p_`v'' - `f_`v'')/r(sd)
}
assert abs(`d_childpov') < 0.25 & abs(`d_lpop') < 0.25
assert `d_unins' < -0.5

display as result "VALIDATION PASSED: 60_ap_09__claim1"
