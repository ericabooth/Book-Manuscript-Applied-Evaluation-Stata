* ----------------------------------------------------------------------------
* Validation script 0774: 60_ap_05__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 199 (Appendices)
* Claim: Example D.2 (60_appendices.tex:184-219): staar_redesign.do outputs, a
* 176,819-row panel, math +6.9 and +1.8, ELA +3.7 and +3.9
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

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
capture mkdir "staar"
foreach f in staar_redesign staar_build_slice {
    copy "$BOOKROOT/code/appendix_d/staar/`f'.do" "staar/`f'.do", replace
}
copy "$BOOKROOT/code/appendix_d/staar/staar_slice.zip" "staar/staar_slice.zip", replace
cd "staar"
do "staar_redesign.do"
cd "$VALDIR"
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0774_60_ap_05__claim1.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
foreach f in staar_slice.csv staar_panel.dta staar_contrasts.dta staar_estimates.csv staar_redesign.log {
    confirm file "staar/`f'"
}
local figs : dir "staar" files "trends_*.png"
assert `: word count `figs'' == 4
use "staar/staar_panel.dta", clear
assert _N == 176819
use "staar/staar_contrasts.dta", clear
list
assert abs(b - 6.9) < 0.05 if subject == "math" & window == "2021-2024"
assert abs(b - 1.8) < 0.05 if subject == "math" & window == "2018-2024"
assert abs(b - 3.7) < 0.05 if subject == "ela" & window == "2021-2024"
assert abs(b - 3.9) < 0.05 if subject == "ela" & window == "2018-2024"
assert _N == 4

display as result "VALIDATION PASSED: 60_ap_05__claim1"
