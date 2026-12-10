* ----------------------------------------------------------------------------
* Validation script 0008: 11_ch_02__claim1
* Book: LaTeXBookCode/src/chapters/11_ch01.tex, line 107 (Chapter 1)
* Claim: text and caption: ch01_reach.do, run from a new folder with no
* $figures, makes figures/ there, simulates the five sites, and runs the
* printed graph, codebook, and QCEW lines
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
global figures "$VALDIR/figures"
capture mkdir "$figures"

* -- setup for this block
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
* a reader's session: no $figures, a new folder
global figures ""
global root ""
mkdir "$VALDIR/reader"
cd "$VALDIR/reader"
* ch01_reach.do as it stands in code/, up to its QCEW section, which
* needs the internet (11_ch_03 runs that block)
mata: L = cat(st_global("BOOKROOT") + "/code/ch01_reach.do")
mata: k = select(1::rows(L), strpos(L, "*--- 4.") :== 1)
mata: assert(rows(k) == 1)
mata: fh = fopen("ch01_upto.do", "w"); for (i = 1; i < k[1]; i++) fput(fh, L[i]); fclose(fh)

* ==================== The block as printed =========================
do ch01_upto.do

* ==================== Checks on what the text says =================
* the do-file made figures/ in the folder it ran from and exported the figure there
confirm file "$VALDIR/reader/figures/ch01_reach.png"
* its simulated sites: two clear the target, and Fork, Cedar, and Bluff fall
* short by 10, 3, and 1 points (caption and do-file comment)
assert _N == 5
gen gap = observed - target
count if gap > 0
assert r(N) == 2
assert gap == -10 if site == "Fork"
assert gap == -3 if site == "Cedar"
assert gap == -1 if site == "Bluff"
* the printed graph lines, the printed QCEW recipe, and the printed
* codebook command are all statements of ch01_reach.do
local tex "$BOOKROOT/LaTeXBookCode/src/chapters/11_ch01.tex"
local do "$BOOKROOT/code/ch01_reach.do"
mata: S = _zz_norm(_zz_block(st_local("tex"), "graph bar (asis) target observed"))
mata: st_local("n1", strofreal(rows(S))); st_local("m1", strofreal(_zz_missing(S, st_local("do"))))
mata: S = _zz_norm(_zz_block(st_local("tex"), "local url "))
mata: st_local("n2", strofreal(rows(S))); st_local("m2", strofreal(_zz_missing(S, st_local("do"))))
mata: S = _zz_block(st_local("tex"), ". sysuse nlsw88, clear")
mata: S = _zz_norm(substr(select(S, substr(S, 1, 2) :== ". "), 3, .))
mata: st_local("n3", strofreal(rows(S))); st_local("m3", strofreal(_zz_missing(S, st_local("do"))))
assert `n1' == 2 & `n2' == 4 & `n3' == 2
assert `m1' == 0 & `m2' == 0 & `m3' == 0

display as result "VALIDATION PASSED: 11_ch_02__claim1"
