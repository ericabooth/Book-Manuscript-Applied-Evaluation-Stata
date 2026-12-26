* ----------------------------------------------------------------------------
* Validation script 0620: 51_ch_07__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 259 (Chapter 13)
* Claim: callout (51_ch13.tex:268): in a test folder of three step files, one
* seeded with a failing assert, the loop printed FAIL 120_clean.do for the
* seeded step and pass for the two clean ones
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* -- setup for this block
capture mkdir "steps"
file open h using "steps/110_import.do", write replace
file write h `"sysuse nlsw88, clear"' _n
file write h `"assert _N == 2246"' _n
file write h `"di "STEP 110 PASSED""' _n
file close h
file open h using "steps/120_clean.do", write replace
file write h `"* 120_clean.do"' _n
file write h `"sysuse nlsw88, clear"' _n
file write h `"gen byte lowpay = wage < 5 if !missing(wage)"' _n
file write h `"assert !missing(lowpay)"' _n
file write h `"assert inlist(lowpay, 0, 1)"' _n
file write h `"isid idcode"' _n
file write h `"count if lowpay"' _n
file write h `"assert r(N) == 132"' _n
file write h `"di as result "STEP 120 PASSED""' _n
file close h
file open h using "steps/130_table.do", write replace
file write h `"sysuse nlsw88, clear"' _n
file write h `"tabulate race"' _n
file write h `"di "STEP 130 PASSED""' _n
file close h
* the batch Stata that started this script, for the stata-se on PATH
* (console Stata on macOS reports c(os) as Unix; c(machine_type) names the Mac)
local mac = strpos(c(machine_type), "Mac") > 0
local exe ""
if `mac' & c(MP) local exe "`c(sysdir_stata)'StataMP.app/Contents/MacOS/stata-mp"
else if `mac' & c(SE) local exe "`c(sysdir_stata)'StataSE.app/Contents/MacOS/stata-se"
else if c(os) == "Unix" & c(MP) local exe "`c(sysdir_stata)'stata-mp"
else if c(os) == "Unix" & c(SE) local exe "`c(sysdir_stata)'stata-se"
capture confirm file "`exe'"
if _rc | c(os) == "Windows" {
    display "VALIDATION SKIPPED: the loop is a bash script for macOS and Linux, and no batch Stata/MP or Stata/SE executable was found"
    exit
}

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
python:
import os, sys
from sfi import Macro
os.environ["STATA"] = Macro.getLocal("exe")
sys.path.insert(0, "$BOOKROOT/validation")
from bookblocks import block, sh
rc, out, err = sh(block("51_ch_07"), cwd="steps")
print(out)
end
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0620_51_ch_07__claim1.claims.txt" `=c(stata_version) < 18'
_return restore _vblock

* ==================== Checks on what the text says =================
confirm file "steps/120_clean.log"
mata: st_numscalar("r9", any(strtrim(cat("steps/120_clean.log")) :== "r(9);"))
assert scalar(r9) == 1

display as result "VALIDATION PASSED: 51_ch_07__claim1"
