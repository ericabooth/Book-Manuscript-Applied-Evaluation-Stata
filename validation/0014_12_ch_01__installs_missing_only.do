* ----------------------------------------------------------------------------
* Validation script 0014: 12_ch_01__installs_missing_only
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 55 (Chapter 2)
* Variant: text and Exercise 3: with two of the eight packages missing, the
* loop installs those two and no others; a second run installs nothing (net)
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
ssc install coefplot, replace
ssc install estout, replace
ssc install ftools, replace
ssc install getcensus, replace
ssc install gtools, replace
ssc install jsonio, replace
ssc install reghdfe, replace
ssc install require, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
* two of the eight packages missing from this machine
ado uninstall coefplot
ado uninstall jsonio
capture which coefplot
assert _rc == 111
capture which jsonio
assert _rc == 111

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
foreach pkg in estout coefplot gtools ftools require ///
    reghdfe jsonio getcensus {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0014_12_ch_01__installs_missing_only.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
* ---- helpers: printed blocks and do-files as lists of statements ----
mata:
string colvector _zz_norm(string colvector L)
{
    string colvector out
    string scalar acc, l
    real scalar i, p
    out = J(0, 1, "")
    acc = ""
    for (i = 1; i <= rows(L); i++) {
        l = L[i]
        p = strpos(l, "///")
        if (p) {
            acc = acc + substr(l, 1, p - 1) + " "
            continue
        }
        l = ustrregexra(acc + l, "(^|\s)//.*$", "")
        acc = ""
        l = strtrim(ustrregexra(l, "\s+", " "))
        if (l == "" | substr(l, 1, 1) == "*") continue
        out = out \ l
    }
    return(out)
}
string colvector _zz_block(string scalar tex, string scalar first)
{
    string colvector L, B
    real scalar i, j
    L = cat(tex)
    for (i = 1; i < rows(L); i++) {
        if (strtrim(L[i]) == "\begin{verbatim}" & strpos(L[i + 1], first) == 1) {
            B = J(0, 1, "")
            for (j = i + 1; j <= rows(L); j++) {
                if (strtrim(L[j]) == "\end{verbatim}") break
                B = B \ L[j]
            }
            return(B)
        }
    }
    printf("{err}no printed block in %s starts with: %s\n", tex, first)
    exit(error(111))
}
real scalar _zz_missing(string colvector S, string scalar dofile)
{
    string colvector D
    real scalar i, n
    D = _zz_norm(cat(dofile))
    n = 0
    for (i = 1; i <= rows(S); i++) {
        if (!anyof(D, S[i])) {
            printf("{err}printed in the text but not in %s:\n  %s\n", dofile, S[i])
            n++
        }
    }
    return(n)
}
end
mata: L = cat("$VALDIR/block_output.log")
mata: st_local("ninst", strofreal(sum(strpos(L, "installation complete.") :> 0)))
mata: st_local("nchk", strofreal(sum(strpos(L, "consistency and verifying") :> 0)))
assert `ninst' == 2 & `nchk' == 2
* the second run of the printed loop installs nothing
local tex "$BOOKROOT/LaTeXBookCode/src/chapters/12_ch02.tex"
mata: B = _zz_block(st_local("tex"), "foreach pkg in estout coefplot")
mata: fh = fopen("loop_again.do", "w"); for (i = 1; i <= rows(B); i++) fput(fh, B[i]); fclose(fh)
log using "$VALDIR/second_run.log", text replace name(second)
do loop_again.do
log close second
mata: L = cat("$VALDIR/second_run.log")
mata: st_local("n2", strofreal(sum(strpos(L, "installation complete.") :> 0)))
assert `n2' == 0
foreach p in estout coefplot gtools ftools require reghdfe jsonio getcensus {
    which `p'
}

display as result "VALIDATION PASSED: 12_ch_01__installs_missing_only"
