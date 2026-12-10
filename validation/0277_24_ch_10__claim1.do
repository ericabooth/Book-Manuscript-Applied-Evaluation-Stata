* ----------------------------------------------------------------------------
* Validation script 0277: 24_ch_10__claim1
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 260 (Chapter 6)
* Claim: text: a folder of clean.do, merge.do, and analysis.do scans in name
* order, which sorts analysis.do to the front; listing the files explicitly
* puts them back in order (no raw data exist here, so this also shows a scan
* runs on files whose data you lack)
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
ssc install mergemap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
capture mkdir inherited
foreach f in clean merge analysis {
    tempname fh
    file open `fh' using "inherited/`f'.do", write text replace
    file write `fh' `"use "raw/roster.dta", clear"' _n
    file close `fh'
}

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
mergemap inherited/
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0277_24_ch_10__claim1.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
capture frame drop _zzj
frame create _zzj
frame _zzj {
    import delimited journal.tsv, delimiters(tab) varnames(1) stringcols(_all) clear
    assert _N == 3
    assert strpos(dofile[1], "analysis.do") & strpos(dofile[2], "clean.do") & strpos(dofile[3], "merge.do")
}
frame drop _zzj
mergemap inherited/clean.do inherited/merge.do inherited/analysis.do
capture frame drop _zzj
frame create _zzj
frame _zzj {
    import delimited journal.tsv, delimiters(tab) varnames(1) stringcols(_all) clear
    assert _N == 3
    assert strpos(dofile[1], "clean.do") & strpos(dofile[2], "merge.do") & strpos(dofile[3], "analysis.do")
}
frame drop _zzj

display as result "VALIDATION PASSED: 24_ch_10__claim1"
