* ----------------------------------------------------------------------------
* Validation script 0079: 12_ch_14__claim7
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 448 (Chapter 2)
* Claim: Table 2.2, the speed paragraph, and the Figure 2.6 caption match the
* archived run code/output/ch02_benchmark_2026-12-06.log (StataNow/MP 19.5)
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
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
local alog "$BOOKROOT/code/output/ch02_benchmark_2026-12-06.log"
capture confirm file "`alog'"
if _rc {
    display "VALIDATION SKIPPED: the archived timing log code/output/ch02_benchmark_2026-12-06.log is not in this copy of the book (git does not track code/*/*.log)"
    exit
}

* ==================== The block as printed =========================
* the archived run: its row count and its five summary lines
mata:
A = cat(st_local("alog"))
real rowvector _zz_nums(string colvector A, string scalar key, string scalar re, real scalar n)
{
    real scalar i, k
    real rowvector v
    for (i = 1; i <= rows(A); i++) {
        if (strpos(A[i], key) == 1 & ustrregexm(A[i], re)) {
            v = J(1, n, .)
            for (k = 1; k <= n; k++) v[k] = strtoreal(ustrregexs(k))
            return(v)
        }
    }
    printf("{err}not in the archived log: %s\n", key)
    exit(error(9))
}
nv = "native vs [a-z]+: +([0-9.]+) vs +([0-9.]+) +[(]x *([0-9.]+)[)]"
C = _zz_nums(A, "collapse  38 grp", nv, 3) \ _zz_nums(A, "collapse  200k grp", nv, 3) \ _zz_nums(A, "egen mean 38 grp", nv, 3) \ _zz_nums(A, "egen mean 200k grp", nv, 3)
R = _zz_nums(A, "regression, 200k FE", "areg +([0-9.]+) +xtreg fe +([0-9.]+) +[a-z]+ +([0-9.]+)", 3)
N = _zz_nums(A, "Rows in memory:", "([0-9]+),([0-9]+),([0-9]+)", 3)
st_matrix("zzC", C)
st_matrix("zzR", R)
st_numscalar("zzrows", N[1] * 1e6 + N[2] * 1e3 + N[3])
X = cat(st_global("BOOKROOT") + "/LaTeXBookCode/src/chapters/12_ch02.tex")
real rowvector _zz_row(string colvector X, string scalar key)
{
    real scalar i
    for (i = 1; i <= rows(X); i++) {
        if (strpos(X[i], key) & ustrregexm(X[i], "& +([0-9.]+) +& +([0-9.]+) +& +([0-9.]+)")) return((strtoreal(ustrregexs(1)), strtoreal(ustrregexs(2)), strtoreal(ustrregexs(3))))
    }
    printf("{err}no table row in 12_ch02.tex for: %s\n", key)
    exit(error(9))
}
T = _zz_row(X, "collapse}, 38 groups") \ _zz_row(X, "collapse}, 200{,}000 groups") \ _zz_row(X, "egen} mean, 38 groups") \ _zz_row(X, "egen} mean, 200{,}000 groups")
G = _zz_row(X, "texttt{areg} vs") \ _zz_row(X, "texttt{xtreg, fe} vs")
st_matrix("zzT", T)
st_matrix("zzG", G)
end
matrix list zzC
matrix list zzR
matrix list zzT
matrix list zzG

* ==================== Checks on what the text says =================
* the 2,001,186-row file
assert scalar(zzrows) == 2001186
* each table row: the archived seconds and speedups, as printed
forvalues j = 1/4 {
    assert zzT[`j', 1] == zzC[`j', 1] & zzT[`j', 2] == zzC[`j', 2] & zzT[`j', 3] == zzC[`j', 3]
}
forvalues j = 1/2 {
    assert zzG[`j', 1] == zzR[1, `j'] & zzG[`j', 2] == zzR[1, 3]
    assert abs(zzG[`j', 3] - zzR[1, `j'] / zzR[1, 3]) < .05
}
* collapse: "the job took a quarter of a second or less either way"
assert max(zzC[1, 1], zzC[1, 2], zzC[2, 1], zzC[2, 2]) <= .25
* table: "The difference is two hundredths of a second"; "Raising the group
* count 5,000-fold costs native Stata less than a tenth of a second"
assert abs(zzC[1, 1] - zzC[1, 2] - .02) < .005 & zzC[2, 1] - zzC[1, 1] < .1
assert round(200000 / 38, 1000) == 5000
* egen: "about one second with 38 groups and closer to two with 200,000, and
* took [the community command] about one-tenth of a second in both cases";
* table: "It saves
* about a second per call"
assert abs(zzC[3, 1] - 1) < .25 & abs(zzC[4, 1] - 2) < abs(zzC[4, 1] - 1)
assert abs(zzC[3, 2] - .1) <= .05 & abs(zzC[4, 2] - .1) <= .05
assert abs(zzC[3, 1] - zzC[3, 2] - 1) < .25
* caption: "about 13 to 17 times faster on egen"
assert round(zzC[3, 3]) == 13 & round(zzC[4, 3]) == 17
* regression: "[the community command] fit the model in about a second, against three seconds
* for areg and five for xtreg, fe"
assert round(zzR[1, 3]) == 1 & round(zzR[1, 1]) == 3 & round(zzR[1, 2]) == 5

display as result "VALIDATION PASSED: 12_ch_14__claim7"
