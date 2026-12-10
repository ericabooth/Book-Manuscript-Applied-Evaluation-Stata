* ----------------------------------------------------------------------------
* Validation script 0051: 12_ch_06__claim7
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
* Claim: box: builddocs renders website/index.html with webdoc2 and finds a
* custom header.html on the adopath from another folder; without builddocs the
* page is plain; a failed render keeps the plain page and the run succeeds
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
ssc install webdoc, replace
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
* webdoc2 needs Ben Jann's webdoc (both installed above)
which webdoc
which webdoc2
* a custom theme: header.html with a marker, kept in PERSONAL
net get webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace
capture mkdir "`c(sysdir_personal)'"
copy "header.html" "`c(sysdir_personal)'header.html", replace
file open fh using "`c(sysdir_personal)'header.html", write append
file write fh "<!-- custom theme 7731 -->" _n
file close fh
erase "header.html"
mkdir "$VALDIR/elsewhere"
mkdir "$VALDIR/sites"

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
cd "$VALDIR/elsewhere"
projectbuilder Styled, path("$VALDIR/sites") builddocs
projectbuilder Plain, path("$VALDIR/sites")
cd "$VALDIR"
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0051_12_ch_06__claim7.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
mata: s = invtokens(cat("$VALDIR/sites/Styled/_documentation/website/index.html")', char(10))
mata: p = invtokens(cat("$VALDIR/sites/Plain/_documentation/website/index.html")', char(10))
mata: st_local("styled", strofreal(strpos(s, "custom theme 7731") > 0 & strpos(s, "Install webdoc2 for a richer rendering") == 0))
mata: st_local("plain", strofreal(strpos(p, "Install webdoc2 for a richer rendering") > 0 & strpos(p, "custom theme 7731") == 0))
assert `styled' == 1 & `plain' == 1
* a render that fails: a webdoc2 that stops with r(601), first on the adopath
mkdir "$VALDIR/broken"
file open fh using "$VALDIR/broken/webdoc2.ado", write replace
file write fh "program webdoc2" _n "    exit 601" _n "end" _n
file close fh
adopath ++ "$VALDIR/broken"
discard
log using "$VALDIR/broken.log", text replace name(broken)
projectbuilder Broken, path("$VALDIR/sites") builddocs
log close broken
mata: b = invtokens(cat("$VALDIR/sites/Broken/_documentation/website/index.html")', char(10))
mata: st_local("kept", strofreal(strpos(b, "Install webdoc2 for a richer rendering") > 0))
mata: st_local("said", strofreal(strpos(invtokens(cat("$VALDIR/broken.log")', char(10)), "webdoc2 render did not finish (r(601))") > 0))
assert `kept' == 1 & `said' == 1

display as result "VALIDATION PASSED: 12_ch_06__claim7"
