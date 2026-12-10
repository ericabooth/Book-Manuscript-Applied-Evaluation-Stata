* ----------------------------------------------------------------------------
* Validation script 0767: 60_ap_02__claim2
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 87 (Appendices)
* Claim: Appendix C (60_appendices.tex:66, 97): 01_install.do installs the
* packages the companion do-files call and leaves out validemail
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

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
local ext "do"
copy "$BOOKROOT/code/01_install.`ext'" "install_check.`ext'", replace
do "install_check.`ext'"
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0767_60_ap_02__claim2.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
* every package an install line of the file names is now installed
mata:
L = strtrim(cat("install_check." + st_local("ext")))
names = J(1, 0, "")
skip = 0
for (i = 1; i <= rows(L); i++) {
    if (regexm(L[i], "^local all_ssc ")) skip = 1
    if (regexm(L[i], "^[*]--- The book's own packages on GitHub")) skip = 0
    if (skip) continue
    if (regexm(L[i], "^foreach pkg in ")) {
        s = subinstr(L[i], "foreach pkg in ", "")
        while (!strpos(L[i], "{")) {
            i++
            s = s + " " + L[i]
        }
        s = subinstr(subinstr(s, "///", ""), "{", "")
        names = names, tokens(s)
    }
    else if (regexm(L[i], "(ssc|net) install ([a-z0-9_]+)")) names = names, regexs(2)
}
st_local("names", invtokens(uniqrows(names')'))
end
display "install lines name: `names'"
assert `: word count `names'' >= 30
* (names are split in two below, so the script does not install them first)
foreach p of local names {
    if "`p'" == "lib" + "json" findfile `p'.mlib
    else if inlist("`p'", "google" + "sheets", "spark" + "ta2") & c(stata_version) < 17 continue
    else findfile `p'.ado
}
* and the eighteenth SSC package of the appendix loop is not
local v = "valid" + "email"
capture findfile `v'.ado
assert _rc == 601

display as result "VALIDATION PASSED: 60_ap_02__claim2"
