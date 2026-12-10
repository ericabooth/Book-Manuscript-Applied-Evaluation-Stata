* ----------------------------------------------------------------------------
* Validation script 0784: 60_ap_09__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 296 (Appendices)
* Claim: prose claim (audit 2026-12-05): text (Appendix E, Stage 7): "Across
* all 24 specifications the gap stays negative, from -3,485 to -1,335, and
* dropping any one peer moves it to between -2,243 and -1,531 ... (an overlap
* score of 0.05) ... (-2,282)". r(loo)/r(dropfactor) columns are gap, npeers,
* jaccard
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

* -- setup for this block
    destring populationrawvalue, gen(popn) force
    gen double lpop = ln(popn)

* ==================== The block as printed =========================
peerpick childpov unins lpop, id(digitfipscode) focal(48479) ///
    name(name) strata(state) k(10) outcome(ypll)
peerpick spec, k(5 10 15) distance(all) dropone
local nspec = r(n_spec)
local gmin = r(gap_min)
local gmax = r(gap_max)
peerpick stability
matrix L = r(loo)
matrix D = r(dropfactor)
matlist L
matlist D

* ==================== Checks on what the text says =================
assert `nspec' == 24
assert round(`gmin') == -3485 & round(`gmax') == -1335
local c = colnumb(L, "gap")
mata: G = st_matrix("L")[., strtoreal(st_local("c"))]
mata: st_numscalar("lmin", min(G)); st_numscalar("lmax", max(G))
assert round(lmin) == -2243 & round(lmax) == -1531
local r = rownumb(D, "lpop")
assert round(D[`r', colnumb(D, "gap")]) == -2282
assert abs(D[`r', colnumb(D, "jaccard")] - 0.05) < 0.005

display as result "VALIDATION PASSED: 60_ap_09__claim2"
