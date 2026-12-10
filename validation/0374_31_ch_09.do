* ----------------------------------------------------------------------------
* Validation script 0374: 31_ch_09
* Book: LaTeXBookCode/src/chapters/31_ch07.tex, line 233 (Chapter 7)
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
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
* simulated: 50 sites
clear
set seed 20260706
set obs 50
gen n = 5 + int(495*runiform()^2)
gen y = rbinomial(n, rbeta(8, 32))
rateshrink, success(y) denominator(n) ///
    generate(pshrunk) ci(95) rel(reliab)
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0374_31_ch_09.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
_return hold _zzr
preserve
capture noisily {
_return restore _zzr, hold
local _a = r(alpha)
local _b = r(beta)
* the manual moment estimator of ch07_trust.do, on the same sites
gen praw  = y/n
* Empirical-Bayes (beta-binomial) shrinkage, moment estimator:
quietly summarize praw
scalar pbar = r(mean)
scalar s2   = r(Var)
gen sampv   = pbar*(1 - pbar)/n
quietly summarize sampv
scalar tau2 = max(s2 - r(mean), 1e-6)        // between-site variance
scalar M    = pbar*(1 - pbar)/tau2 - 1       // prior sample size
assert reldif(`_a' + `_b', scalar(M)) < 1e-6
assert reldif(`_a', scalar(M)*scalar(pbar)) < 1e-6
assert reldif(pshrunk, (y + scalar(M)*scalar(pbar))/(n + scalar(M))) < 1e-6
* ci(95) adds a Beta posterior interval around each shrunken rate
confirm numeric variable pshrunk_lb pshrunk_ub
assert pshrunk_lb <= pshrunk & pshrunk <= pshrunk_ub
assert reldif(pshrunk_lb, invibeta(y + `_a', n - y + `_b', .025)) < 1e-6
assert reldif(pshrunk_ub, invibeta(y + `_a', n - y + `_b', .975)) < 1e-6
scalar drop pbar s2 tau2 M
}
local _zz_rc = _rc
restore
_return restore _zzr
if `_zz_rc' exit `_zz_rc'
local a = r(alpha)
local b = r(beta)
local mr = r(meanrel)
assert abs(`a' - 24.4) < .05 & abs(`b' - 89.1) < .05
assert abs(`a' + `b' - 113.5) < .05
assert abs(`mr' - 0.48) < .005
assert abs(reliab - n/(n + `a' + `b')) < 1e-6
summarize reliab, meanonly
assert abs(r(mean) - 0.48) < .005
gen double _mv = abs(pshrunk - y/n)
gsort -_mv
assert y[1] == 0 & abs(pshrunk[1] - .206) < .0005
assert abs(reliab[1] - n[1]/(n[1] + `a' + `b')) < 1e-6
drop _mv

display as result "VALIDATION PASSED: 31_ch_09"
