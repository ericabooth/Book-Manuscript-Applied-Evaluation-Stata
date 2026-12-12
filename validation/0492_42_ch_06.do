* ----------------------------------------------------------------------------
* Validation script 0492: 42_ch_06
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 221 (Chapter 10)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'googlechart needs Stata~17 or later' (googlechart box)"
    exit
}

* Packages this block uses, installed into the empty folder above
ssc install googlechart, replace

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

* -- setup for this block
capture mkdir "$VALDIR/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "$VALDIR/data/chr_states_2025.csv", replace
copy "$BOOKROOT/code/data/chr_states_panel.csv" "$VALDIR/data/chr_states_panel.csv", replace

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
local DATA "`c(pwd)'/data"
local OUT  "`c(pwd)'/googlechart_charts"
capture mkdir "`OUT'"
import delimited using ///
    "`DATA'/chr_states_2025.csv", varnames(1) clear
googlechart uninsured, name(geo_code) type(geo)  ///
    georegion("US") georesolution("us-states")   ///
    scheme(blues)                                 ///
    download datatable downloadpos(below)         ///
    title("Uninsured rate by state, CHR 2025 release") ///
    note("Source: County Health Rankings & Roadmaps 2025.") ///
    width(960) height(560) noopen                 ///
    export("`OUT'/01_geo_uninsured.html")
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0492_42_ch_06.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
confirm file "`OUT'/01_geo_uninsured.html"
assert _N == 51
mata: st_local("src", strofreal(sum(strpos(cat(st_local("OUT") + "/01_geo_uninsured.html"), "Source: County Health Rankings") :> 0)))
assert `src' > 0
quietly summarize uninsured
assert abs(r(max) - 18.8) < 1e-5 & abs(r(min) - 2.9) < 1e-5
assert geo_code == "US-TX" if uninsured == r(max)
assert usps == "MA" if uninsured == r(min)
gsort -uninsured
foreach s in FL GA MS OK AK NV {
    quietly count if usps == "`s'" & _n <= 8
    assert r(N) == 1
}
mata: st_local("g", strofreal(sum(strpos(cat(st_local("OUT") + "/01_geo_uninsured.html"), "gstatic.com") :> 0)))
assert `g' > 0

display as result "VALIDATION PASSED: 42_ch_06"
