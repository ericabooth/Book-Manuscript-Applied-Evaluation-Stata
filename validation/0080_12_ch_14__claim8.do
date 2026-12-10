* ----------------------------------------------------------------------------
* Validation script 0080: 12_ch_14__claim8
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 448 (Chapter 2)
* Claim: text: on Stata 16.1, native collapse took about one and two seconds
* and gcollapse under two-tenths (archived run
* code/output/ch02_benchmark_2026-12-09_stata16.1.log)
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
local alog "$BOOKROOT/code/output/ch02_benchmark_2026-12-09_stata16.1.log"
capture confirm file "`alog'"
if _rc {
    display "VALIDATION SKIPPED: the archived timing log code/output/ch02_benchmark_2026-12-09_stata16.1.log is not in this copy of the book (git does not track code/*/*.log)"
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
end
matrix list zzC
matrix list zzR

* ==================== Checks on what the text says =================
assert scalar(zzrows) == 2001186
assert round(zzC[1, 1]) == 1 & round(zzC[2, 1]) == 2
assert zzC[1, 2] < .2 & zzC[2, 2] < .2

display as result "VALIDATION PASSED: 12_ch_14__claim8"
