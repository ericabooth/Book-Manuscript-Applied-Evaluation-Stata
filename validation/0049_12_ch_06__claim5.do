* ----------------------------------------------------------------------------
* Validation script 0049: 12_ch_06__claim5
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
* Claim: descsave paragraph and margin: 300_labels.do writes a .dta and an
* .xlsx codebook; the description is stamped into 000_control.do and the
* documentation page; the srctag line, uncommented, stamps each variable with
* the raw folder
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace
ssc install srctag, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
local demo "$VALDIR"
capture mkdir "`demo'/drop"
clear
input str12 dept double total_spend
"Health"      1250000
"Parks"        640000
"Libraries"    410000
"Transport"   2300000
end
gen int fy = 2024
export delimited using "`demo'/drop/budget_fy2024.csv", replace
replace fy = 2025
replace total_spend = round(total_spend*1.03)
export delimited using "`demo'/drop/budget_fy2025.csv", replace
clear
ssc install descsave, replace

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
projectbuilder Docs1, data("drop") description("County budget CSVs, one per FY") descsave
do "Docs1/_code/000_control.do"
do "$code/300_labels.do"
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0049_12_ch_06__claim5.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
* the codebook export: one row per variable of the analytic file
confirm file "$docs/Docs1_codebook.xlsx"
use "$docs/Docs1_codebook.dta", clear
assert _N == 3
assert inlist(name, "dept", "total_spend", "fy")
* the description in the control file's header and on the documentation page
mata: C = cat("$code/000_control.do")
mata: st_local("h", strofreal(any(C :== "* County budget CSVs, one per FY")))
assert `h' == 1
mata: st_local("w", strofreal(strpos(invtokens(cat("$docs/website/index.html")', char(10)), "County budget CSVs, one per FY") > 0))
assert `w' == 1
* the commented-out lineage line, switched on, stamps every variable with
* the raw folder (srctag records the source() text)
mata: L = cat("$code/300_labels.do")
mata: k = select(1::rows(L), strpos(strtrim(L), "* srctag _all") :== 1)
mata: assert(rows(k) == 1)
mata: L[k[1]] = subinstr(L[k[1]], "* srctag", "srctag", 1)
mata: fh = fopen("$code/300_labels_on.do", "w"); for (i = 1; i <= rows(L); i++) fput(fh, L[i]); fclose(fh)
do "$code/300_labels_on.do"
use "$cleaned/Docs1_analytic.dta", clear
foreach v in dept total_spend fy {
    local s : char `v'[source]
    assert `"`s'"' == "$raw"
}

display as result "VALIDATION PASSED: 12_ch_06__claim5"
