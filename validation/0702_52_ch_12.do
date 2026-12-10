* ----------------------------------------------------------------------------
* Validation script 0702: 52_ch_12
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 359 (Chapter 14)
* Runs the block as printed, compares its printed output with the log, then
* checks the text's claims about it.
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
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* -- setup for this block
adopath ++ "$BOOKROOT/code/rawsweep"
capture mkdir "raw"
capture mkdir "raw/intake"
local dir "raw/intake"
foreach f in referrals.csv notes.csv failed.csv {
    capture erase "`dir'/`f'"
}
file open h using "`dir'/referrals.tmp", write replace
file write h "id,site,score" _n "1,3,12" _n "2,5,9" _n
file close h
file open h using "`dir'/notes.tmp", write replace
file write h "id,note" _n `"1,"call 512-555-0173 re: schedule""' _n
file close h
* file write ends lines with CR LF on Windows; Unix line ends keep the byte
* counts the same as in the book on every system
foreach f in referrals notes {
    filefilter "`dir'/`f'.tmp" "`dir'/`f'.csv", from(\W) to(\U) replace
    erase "`dir'/`f'.tmp"
}
file open h using "`dir'/failed.csv", write replace
file close h

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
rawsweep, directory("raw/intake") pii clear
* keep the block's r() results for the checks below
_return hold _vblock
log close vblock

* Compare the printed output with this run's log: every printed line, with
* runs of spaces collapsed, must appear in the log. A printed ".../" stands
* for the start of a path the book shortens. Rule lines (---, +--+) are not
* compared, nor is the book's "(output omitted)" marker. A printed r(#);
* line is checked against the return code.
* A printed line that is one number, such as 24, must match a whole number
* in the log: 124 or 24.5 does not count as a match.
* A date and time such as 26 Nov 2026 08:15:28 matches any date and time,
* because it records when the book's run happened.
* On releases before Stata 19, a printed line with no digits that is not in
* the log is reported as a header laid out differently, not as a failure
* (the book says older releases lay out some table headers differently).
* On those releases case is ignored, and Coef. matches Coefficient and Ho:
* matches H0:, the older spellings of the same column titles.
capture program drop _vcompare
program define _vcompare
    args logf expf rc ci
    if "`ci'" == "" local ci 0
    mata: _vcompare(`"`logf'"', `"`expf'"', `rc', `ci')
end
mata:
string scalar _vnorm(string scalar s)
{
    string scalar t
    t = ustrregexra(s, "\s*\b[0-9]{1,2} (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) [0-9]{4},? [0-9]{2}:[0-9]{2}(:[0-9]{2})?", "<time>")
    return(strtrim(ustrregexra(t, "\s+", " ")))
}
string scalar _vold(string scalar s)
{
    string scalar t
    t = ustrregexra(strlower(s), "\bcoefficient\b", "coef.")
    return(ustrregexra(t, "\bho:", "h0:"))
}
real scalar _vnum(string scalar hay, string scalar n)
{
    real scalar p, q, k
    string scalar b, a
    k = strlen(n)
    q = 0
    p = strpos(hay, n)
    while (p > 0) {
        b = (q + p > 1 ? substr(hay, q + p - 1, 1) : " ")
        a = substr(hay, q + p + k, 1)
        if (!ustrregexm(b, "[0-9.-]") & !ustrregexm(a, "^[0-9]$") & !(a == "." & ustrregexm(substr(hay, q + p + k + 1, 1), "^[0-9]$"))) return(1)
        q = q + p
        p = strpos(substr(hay, q + 1, .), n)
    }
    return(0)
}
void _vcompare(string scalar logf, string scalar expf, real scalar rc, real scalar ci)
{
    string colvector L, E, N, miss, hdr
    string scalar all, n, m
    string rowvector pc
    real scalar i, j, k, p, ok, nchk, older
    L = cat(logf)
    E = cat(expf)
    if (ci) {
        L = strlower(L)
        E = strlower(E)
    }
    N = J(0, 1, "")
    all = ""
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 2) == "> " & rows(N)) {
            N[rows(N)] = N[rows(N)] + substr(L[i], 3, .)
            all = all + substr(L[i], 3, .)
        }
        else {
            N = N \ L[i]
            all = all + " " + L[i]
        }
    }
    N = N \ L
    for (i = 1; i <= rows(N); i++) N[i] = _vnorm(N[i])
    all = _vnorm(all)
    miss = J(0, 1, "")
    hdr = J(0, 1, "")
    older = (st_numscalar("c(stata_version)") < 19)
    if (older) {
        for (i = 1; i <= rows(N); i++) N[i] = _vold(N[i])
        all = _vold(all)
    }
    nchk = 0
    for (i = 1; i <= rows(E); i++) {
        n = _vnorm(E[i])
        if (n == "" | ustrregexm(n, "^[-+|=\s.]*$")) continue
        if (n == "(output omitted)") continue
        if (ustrregexm(n, "^r\(([0-9]+)\);$")) {
            if (strtoreal(ustrregexs(1)) != rc) miss = miss \ (n + "   (return code was " + strofreal(rc) + ")")
            continue
        }
        nchk++
        if (older) n = _vold(n)
        if (ustrregexm(n, "^[-+]?[0-9][0-9,]*([.][0-9]+)?%?$")) ok = anyof(N, n) | _vnum(all, n)
        else ok = anyof(N, n) | strpos(all, n) > 0
        if (!ok & strpos(n, ".../")) {
            pc = tokens(subinstr(n, ".../", char(1)), char(1))
            pc = select(pc, pc :!= char(1))
            for (j = 1; j <= rows(N) & !ok; j++) {
                p = 1
                ok = 1
                for (k = 1; k <= cols(pc); k++) {
                    m = substr(N[j], p, .)
                    if (strpos(m, pc[k]) == 0) {
                        ok = 0
                        break
                    }
                    p = p + strpos(m, pc[k]) + strlen(pc[k]) - 1
                }
            }
        }
        if (!ok & older & !ustrregexm(n, "[0-9]")) {
            hdr = hdr \ n
            continue
        }
        if (!ok) miss = miss \ n
    }
    for (i = 1; i <= rows(hdr); i++) printf("{txt}  header line laid out differently on this older release: %s\n", hdr[i])
    printf("{txt}printed output: %f lines compared, %f not found in the log\n", nchk, rows(miss))
    for (i = 1; i <= rows(miss); i++) printf("{err}  not in log: %s\n", miss[i])
    if (rows(miss)) exit(error(9))
}
end
* The printed output is in 0702_52_ch_12.expected.txt
_vcompare "$VALDIR/block_output.log" "$VALDIR/0702_52_ch_12.expected.txt" $VAL_BLKRC
_return restore _vblock

* ==================== Checks on what the text says =================
assert _N == 3
confirm variable filename bytes pii_hits
assert pii_hits == 1 if filename == "notes.csv"
assert pii_hits == 0 if filename != "notes.csv"
assert bytes == 0 if filename == "failed.csv"
return list
assert r(files) == 3 & r(flagged) == 1

display as result "VALIDATION PASSED: 52_ch_12"
