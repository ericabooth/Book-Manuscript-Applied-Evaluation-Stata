* ----------------------------------------------------------------------------
* Validation script 0078: 12_ch_14__claim6
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 455 (Chapter 2)
* Claim: text: the do-file runs the printed graph command, holds Stata/MP to
* one core, restores the core count, asserts equal coefficients, and keeps a
* dated log (run on a light copy)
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
ssc install ftools, replace
ssc install gtools, replace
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
global output "$VALDIR/output"
global figures "$VALDIR/figures"
mata: L = cat(st_global("BOOKROOT") + "/code/ch02_benchmark.do")
mata: k1 = select(1::rows(L), strpos(L, "expand 891 ") :== 1); k2 = select(1::rows(L), strpos(L, "gen long gid = mod(_n, 200000)") :== 1)
mata: assert(rows(k1) == 1 & rows(k2) == 1)
mata: L[k1] = "expand 9"; L[k2] = "gen long gid = mod(_n, 2000)"
mata: fh = fopen("bench_light.do", "w"); for (i = 1; i <= rows(L); i++) fput(fh, L[i]); fclose(fh)
* the full file: 2,246 rows x 891 = 2,001,186, with 200,000 groups
sysuse nlsw88, clear
assert _N * 891 == 2001186
local ncpu0 = c(processors)

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
do bench_light.do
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0078_12_ch_14__claim6.claims.txt" `=c(stata_version) < 18'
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
local tex "$BOOKROOT/LaTeXBookCode/src/chapters/12_ch02.tex"
local do "$BOOKROOT/code/ch02_benchmark.do"
* the printed graph command is the do-file's
mata: S = _zz_norm(_zz_block(st_local("tex"), "* one row per timing: sec"))
mata: st_local("ng", strofreal(rows(S))); st_local("mg", strofreal(_zz_missing(S, st_local("do"))))
assert `ng' == 2 & `mg' == 0
* one core while timing, the machine's count restored at the end
mata: D = _zz_norm(cat(st_local("do")))
mata: st_local("p1", strofreal(any(D :== "capture set processors 1")))
mata: st_local("p2", strofreal(any(D :== "capture set processors " + char(96) + "ncpu" + char(39))))
assert `p1' == 1 & `p2' == 1
assert c(processors) == `ncpu0'
* the dated log and the figure
local today : display %tdCY-N-D date("$S_DATE", "DMY")
confirm file "$output/ch02_benchmark_`today'.log"
confirm file "$figures/ch02_benchmark.png"

display as result "VALIDATION PASSED: 12_ch_14__claim6"
