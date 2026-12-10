* ----------------------------------------------------------------------------
* Validation script 0015: 12_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 55 (Chapter 2)
* Claim: text: the eight printed names are an excerpt of 01_install.do, which
* installs every one of them, convertanything and combineall too, in more
* groups by source (SSC and GitHub lines)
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install estout, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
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
mata:
string rowvector _zz_installs(string colvector D)
{
    string rowvector names, t
    string scalar l, p
    real scalar i, j, depth, skip
    names = J(1, 0, "")
    depth = 0
    skip = 0
    for (i = 1; i <= rows(D); i++) {
        l = D[i]
        // the loop of Appendix C sits behind a switch that is off
        if (substr(l, 1, 3) == "if " & strpos(l, "all_ssc")) skip = depth + 1
        if (!skip) {
            t = tokens(l)
            // (Mata evaluates every operand of &, so test the length first)
            if (cols(t) > 4) {
                if (t[1] == "foreach" & t[2] == "pkg" & t[3] == "in" & t[cols(t)] == "{") names = names, t[4..cols(t) - 1]
            }
            for (j = 1; j < cols(t) - 1; j++) {
                if ((t[j] == "ssc" | t[j] == "net") & t[j + 1] == "install") {
                    p = subinstr(t[j + 2], ",", "")
                    if (!strpos(p, char(96))) names = names, p
                }
            }
        }
        depth = depth + (substr(l, -1, 1) == "{") - (l == "}")
        if (skip & depth < skip) skip = 0
    }
    return(names)
}
end


* ==================== The block as printed =========================
local tex "$BOOKROOT/LaTeXBookCode/src/chapters/12_ch02.tex"
mata: S = _zz_norm(_zz_block(st_local("tex"), "foreach pkg in estout coefplot"))
mata: T = tokens(S[1]); P = T[4..cols(T) - 1]
mata: D = _zz_norm(cat(st_global("BOOKROOT") + "/code/01_install.do"))
mata: I = uniqrows(_zz_installs(D)')'
mata: printf("01_install.do installs %f packages:\n%s\n", cols(I), invtokens(I))
mata: W = P, ("convertanything", "combineall"); ok = J(1, cols(W), 0)
mata: for (i = 1; i <= cols(W); i++) ok[i] = anyof(I, W[i])
mata: miss = select(W, !ok)
mata: st_local("np", strofreal(cols(P))); st_local("ni", strofreal(cols(I))); st_local("miss", invtokens(miss))
* the groups by source: section heads, ssc install lines, and net install lines from GitHub
mata: R = cat(st_global("BOOKROOT") + "/code/01_install.do")
mata: st_local("nhead", strofreal(sum(strpos(R, "*--- ") :== 1)))
mata: st_local("nssc", strofreal(sum(strpos(D, "ssc install ") :> 0)))
mata: st_local("ngh", strofreal(sum((strpos(D, "net install ") :> 0) :& (strpos(D, "raw.githubusercontent.com") :> 0 :| strpos(D, "gh'") :> 0))))

* ==================== Checks on what the text says =================
display "printed names: `np'; installed by 01_install.do: `ni'; missing: `miss'"
assert `np' == 8 & "`miss'" == ""
assert `ni' > 8
assert `nhead' >= 4 & `nssc' >= 3 & `ngh' >= 3

display as result "VALIDATION PASSED: 12_ch_01__claim1"
