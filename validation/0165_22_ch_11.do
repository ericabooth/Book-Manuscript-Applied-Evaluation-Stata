* ----------------------------------------------------------------------------
* Validation script 0165: 22_ch_11
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 302 (Chapter 4)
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
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* -- setup for this block
copy "$BOOKROOT/code/appendix_d/prams/PRAMS-MCH-Indicators-2022-508.xlsx" "PRAMS-MCH-Indicators-2022-508.xlsx", replace
global data "."
global out "."
global fname "PRAMS-MCH-Indicators-2022-508.xlsx"

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
import excel using "$data/$fname", ///
    sheet("Depression") cellrange(A4:F36) clear
rename (A B C D E F) ///
    (state N_unwt n_unwt dep_before dep_before_lo dep_before_hi)
drop N_unwt n_unwt
drop if state == "Sites aggregated*"   // a literal *, not a wildcard
foreach v of varlist dep_before dep_before_lo dep_before_hi {
    destring `v', replace force
}
save "$out/prams22_master.dta", replace
* keep the block's r() results for the checks below
_return hold _vblock
log close vblock

* ---- the messages the text quotes from this block's output ---------------
* Each line of the .claims.txt file beside this script is a string the text
* quotes from the block's output, and the log must contain each one. A line
* that ends in <EOL> must end a log line. On releases where the text says
* nlsw88 labels are lowercase, case is ignored; on releases before Stata 19,
* runs of spaces are compared as one space (older releases align columns
* differently).
capture program drop _vclaims
program define _vclaims
    args logf clf ci
    if "`ci'" == "" local ci 0
    mata: _vclaims(`"`logf'"', `"`clf'"', `ci')
end
mata:
void _vclaims(string scalar logf, string scalar clf, real scalar ci)
{
    string colvector L, N, C, miss
    string scalar c, sq
    real scalar i, j, ok, eol, older
    L = cat(logf)
    C = cat(clf)
    older = (st_numscalar("c(stata_version)") < 19)
    N = J(0, 1, "")
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 2) == "> " & rows(N)) N[rows(N)] = N[rows(N)] + substr(L[i], 3, .)
        else N = N \ L[i]
    }
    N = N \ L
    if (ci) N = strlower(N)
    miss = J(0, 1, "")
    for (i = 1; i <= rows(C); i++) {
        c = C[i]
        if (strtrim(c) == "") continue
        eol = (substr(c, -5, .) == "<EOL>")
        if (eol) c = substr(c, 1, strlen(c) - 5)
        if (ci) c = strlower(c)
        ok = 0
        for (j = 1; j <= rows(N) & !ok; j++) {
            if (eol) ok = (substr(strrtrim(N[j]), -strlen(strrtrim(c)), .) == strrtrim(c))
            else ok = (strpos(N[j], c) > 0)
            if (!ok & older) {
                sq = ustrregexra(strtrim(c), "\s+", " ")
                if (eol) ok = (substr(ustrregexra(strrtrim(N[j]), "\s+", " "), -strlen(sq), .) == sq)
                else ok = (strpos(ustrregexra(N[j], "\s+", " "), sq) > 0)
            }
        }
        if (!ok) miss = miss \ C[i]
    }
    printf("{txt}quoted messages: %f checked, %f not found in the log\n", rows(C), rows(miss))
    for (i = 1; i <= rows(miss); i++) printf("{err}  not in log: %s\n", miss[i])
    if (rows(miss)) exit(error(9))
}
end
_vclaims "$VALDIR/block_output.log" "$VALDIR/0165_22_ch_11.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
assert _N == 32
confirm numeric variable dep_before dep_before_lo dep_before_hi
assert !missing(dep_before, dep_before_lo, dep_before_hi)
assert dep_before_lo <= dep_before & dep_before <= dep_before_hi
count if strpos(state, "Sites aggregated")
assert r(N) == 0
isid state
capture confirm variable N_unwt
assert _rc
capture confirm variable n_unwt
assert _rc
confirm file "$out/prams22_master.dta"
preserve
use "$out/prams22_master.dta", clear
assert _N == 32
confirm numeric variable dep_before dep_before_lo dep_before_hi
restore

display as result "VALIDATION PASSED: 22_ch_11"
