* ----------------------------------------------------------------------------
* Validation script 0775: 60_ap_06__claim1
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 243 (Appendices)
* Claim: Appendix E (60_appendices.tex:230, 286, 288, 290): capstone_chr.do
* writes to the capstone_chr folder of Stata's temporary folder, prints its
* path, leaves its start folder as it was, labels the extract with its name,
* runs stage 7 with peerpick installed, and its binned means climb to the 40
* percent b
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
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
capture mkdir "codecopy"
copy "$BOOKROOT/code/capstone_chr.do" "codecopy/cc0.do", replace
filefilter "codecopy/cc0.do" "codecopy/capstone_chr.do", from("\LQsite\RQ/\LQpath\RQ/analytic_data2024.csv") to("$BOOKROOT/code/raw/chr2024.csv") replace
assert r(occurrences) == 1
erase "codecopy/cc0.do"
cd "codecopy"
do capstone_chr.do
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0775_60_ap_06__claim1.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
* the start folder holds only the do-file afterward
local fs : dir "codecopy" files "*"
assert `: word count `fs'' == 1 & `"`: word 1 of `fs''"' == "capstone_chr.do"
local ds : dir "codecopy" dirs "*"
assert `"`ds'"' == ""
* its files are in the capstone_chr folder of the temporary folder, whose path it prints last
local tmp "`c(tmpdir)'"
if inlist(substr("`tmp'", -1, 1), "/", "\\") local tmp = substr("`tmp'", 1, strlen("`tmp'") - 1)
local work "`tmp'/capstone_chr"
foreach f in chr_2024.csv chr_2024_clean.dta cap_ypll_poverty.png capstone_chr.log {
    confirm file "`work'/`f'"
}
mata:
L = cat("$VALDIR/block_output.log")
s = ""
for (i = 1; i <= rows(L); i++) {
    if (substr(L[i], 1, 2) == "> ") s = s + substr(L[i], 3, .)
    else s = s + char(10) + L[i]
}
s = s + char(10)
end
mata: st_numscalar("pth", strpos(s, char(10) + "Capstone files are in `work'" + char(10)) > 0)
assert scalar(pth) == 1
* stage 7 ran: peerpick is installed for this script (the log echoes both
* branches of the if, so the checks read printed lines, not commands)
mata: C = strtrim(cat("`work'/capstone_chr.log")); pp = "peer" + "pick"
mata: st_numscalar("skip7", any(C :== pp + " not installed; skipping the peer benchmark (stage 7)"))
mata: st_numscalar("ran7", any(strpos(C, pp + " stability: base gap") :== 1))
assert scalar(skip7) == 0 & scalar(ran7) == 1
* stage 6: the extract carries the do-file's name in its label
use "`work'/chr_2024_clean.dta", clear
assert strpos(`"`: data label'"', "capstone_chr.do") > 0
* stage 5: the binned means climb from the lowest bin to the 40 percent bin
gen povbin = round(childpov/5)*5
collapse (mean) ypll (count) n=ypll, by(povbin)
drop if n < 10
sort povbin
list
assert ypll > ypll[_n-1] if _n > 1 & povbin <= 40

display as result "VALIDATION PASSED: 60_ap_06__claim1"
