* ----------------------------------------------------------------------------
* Validation script 0638: 51_ch_16__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 471 (Chapter 13)
* Claim: text (51_ch13.tex:486, 585): ch13_validation.do shows five known
* misses of the gate and exports ch13_agreement.png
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
copy "$BOOKROOT/code/ch13_validation.do" "ch13_validation.do", replace
capture mkdir "ai_privacy_gate"
local fs : dir "$BOOKROOT/code/ai_privacy_gate" files "*"
foreach f of local fs {
    copy "$BOOKROOT/code/ai_privacy_gate/`f'" "ai_privacy_gate/`f'", replace
}
capture mkdir "llmsieve"
local fs : dir "$BOOKROOT/code/llmsieve" files "*"
foreach f of local fs {
    copy "$BOOKROOT/code/llmsieve/`f'" "llmsieve/`f'", replace
}
capture mkdir "faircheck"
local fs : dir "$BOOKROOT/code/faircheck" files "*"
foreach f of local fs {
    copy "$BOOKROOT/code/faircheck/`f'" "faircheck/`f'", replace
}
do ch13_validation.do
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0638_51_ch_16__claim1.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
confirm file "$figures/ch13_agreement.png"
* part (a): five notes go into the gate run whose asserts print AIGATE_LIMIT_TESTS_PASSED
mata: L = strtrim(cat("ch13_validation.do"))
mata: e = select(1::rows(L), L :== "ai_privacy_gate notes, genflag(pattern_hit) noreport"); e = e[rows(e)]
mata: s = select(1::rows(L), L :== "input str244 notes"); s = select(s, s :< e); s = s[rows(s)]
mata: st_numscalar("five", e - s - 2); st_numscalar("isend", L[e-1] == "end")
assert scalar(five) == 5 & scalar(isend) == 1

display as result "VALIDATION PASSED: 51_ch_16__claim1"
