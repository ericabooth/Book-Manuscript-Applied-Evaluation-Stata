* ----------------------------------------------------------------------------
* Validation script 0390: 31_ch_16
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 491 (Chapter 7)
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

* -- setup for this block
clear
set seed 20260704
set obs 5000
gen byte transport = runiform() < 0.30           // truth (human coding)
gen byte ml = cond(transport, runiform() < 0.70, runiform() >= 0.95)
gen byte gold = _n <= 150                         // random: obs order is random

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
quietly summarize ml                   // all machine labels
local p_ml_all = r(mean)
local N = r(N)
local v_ml = r(Var)
gen diff = transport - ml if gold      // human minus machine
quietly summarize diff
local p_corr = `p_ml_all' + r(mean)
local v_gap = r(Var)/r(N)
quietly correlate ml diff if gold, covariance
local cov_md = r(cov_12)
local se_corr = sqrt(`v_ml'/`N' + `v_gap' ///
                     + 2*`cov_md'/`N')
display %5.3f `p_ml_all' "  " %5.3f `p_corr' "  [" ///
    %5.3f `p_corr'-1.96*`se_corr' ", " ///
    %5.3f `p_corr'+1.96*`se_corr' "]"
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0390_31_ch_16.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
assert abs(`p_ml_all' - .234) < .0005
assert abs(`p_corr' - .288) < .0005
assert abs(`p_corr' - 1.96*`se_corr' - .232) < .0005
assert abs(`p_corr' + 1.96*`se_corr' - .343) < .0005
* text: 30 percent prevalence, 70 percent detected, 5 percent of other notes
* flagged; the machine-label prevalence is about 24.5 percent, which
* understates transportation need by about one-fifth
assert reldif(.3*.7 + .7*.05, .245) < 1e-9 & abs((.30 - .245)/.30 - .2) < .02
* the simulated notes follow those rates
quietly summarize transport
assert abs(r(mean) - .30) < .02
quietly summarize ml if transport
assert abs(r(mean) - .70) < .04
quietly summarize ml if !transport
assert abs(r(mean) - .05) < .012

display as result "VALIDATION PASSED: 31_ch_16"
