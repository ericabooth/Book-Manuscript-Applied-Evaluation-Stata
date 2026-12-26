* ----------------------------------------------------------------------------
* Validation script 0439: 32_ch_12
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 325 (Chapter 8)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}
* -- earlier block 32_ch_10 (32_ch08.tex:305)
* If SSC does not list peerpick yet, install it from its repository
capture noisily ssc install peerpick, all replace
if _rc {
    net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
    net get peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
}
* -- earlier block 32_ch_11 (32_ch08.tex:312)
use tx_counties, clear
peerpick pov lpop hisp medage, id(fips5) focal(48479) ///
    name(county_name) strata(metro) k(10) outcome(unins)

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
peerpick spec, k(5 10 15) distance(all) dropone
peerpick placebo
peerpick stability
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0439_32_ch_12.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* r() now holds peerpick stability's results; the spec and placebo r() were replaced (32_ch_11__claim1 and __claim2 test them)
matrix vF = r(dropfactor)
local gb = r(gap_base)
* the replay is the same comparison: Webb 6.8 points above its peers
assert abs(`gb' - 6.8) < 0.05
assert rowsof(vF) == 4
local j = colnumb(vF, "jaccard")
local g = colnumb(vF, "gap")
* dropping percent Hispanic: overlap 0.18 (three peers stay) and a gap of 13.0; any other factor: most of the list stays and the gap stays below 13
assert abs(vF[rownumb(vF, "hisp"), `j'] - 0.18) < 0.005
assert vF[rownumb(vF, "hisp"), colnumb(vF, "shared")] == 3
assert abs(vF[rownumb(vF, "hisp"), `g'] - 13.0) < 0.05
foreach f in pov lpop medage {
    assert vF[rownumb(vF, "`f'"), `j'] > .5 & vF[rownumb(vF, "`f'"), `g'] < 12.9
}
* these four rows are specifications on the curve, so their gaps lie in its 0.3 to 16.7 range
forvalues i = 1/4 {
    assert vF[`i', `g'] > 0.25 & vF[`i', `g'] < 16.75
}
* the three calls leave the original comparison in memory: ten metro peers averaging 29.4, Webb the focal unit
quietly count if pp_peer == 1
assert r(N) == 10
quietly count if pp_peer == 2 & fips5 == "48479"
assert r(N) == 1
quietly summarize unins [aweight=pp_w] if pp_peer == 1
assert abs(r(mean) - 29.4) < 0.05
* prose claim (R2-E5, 2026-12-08): Text: "a Jaccard overlap ... of 0.18 between the new list A and the original ten B"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 32_ch_12"
