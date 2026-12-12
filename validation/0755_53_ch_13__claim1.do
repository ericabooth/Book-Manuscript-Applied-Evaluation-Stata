* ----------------------------------------------------------------------------
* Validation script 0755: 53_ch_13__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 492 (Chapter 15)
* Claim: text (53_ch15.tex:492): ch15_deposit.do runs the R and Python lines
* from inside the deposit after writing it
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
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace force

* -- setup for this block
local pp : env PANDAS_PYTHON
if `"`pp'"' != "" {
    python: import os; from sfi import Macro; os.environ["PATH"] = os.path.dirname(Macro.getLocal("pp")) + os.pathsep + os.environ["PATH"]
}

* ==================== The block as printed =========================
global code "$BOOKROOT/code"
do "$BOOKROOT/code/ch15_deposit.do"

* ==================== Checks on what the text says =================
local tmp "`c(tmpdir)'"
if inlist(substr("`tmp'", -1, 1), "/", "\\") local tmp = substr("`tmp'", 1, strlen("`tmp'") - 1)
local work "`tmp'/ch15_deposit"
confirm file "`work'/nlsw88_deposit/MANIFEST.json"
confirm file "`work'/nlsw88_deposit_v2/README.md"
* R is installed here, so the .rds exists and the R lines ran
confirm file "`work'/nlsw88_deposit/data/nlsw88.rds"
local ci = c(stata_version) < 18
* (older releases label nlsw88 in lower case)
mata: r = cat("`work'/r_out.txt"); p = cat("`work'/py_out.txt")
mata: r = (`ci' ? strlower(r) : r); p = (`ci' ? strlower(p) : p)
mata: q = "Are you covered by a union contract at work?"; q = (`ci' ? strlower(q) : q)
mata: d = "{0: 'Nonunion', 1: 'Union', '.d': " + char(34) + "Don't know" + char(34) + "}"; d = (`ci' ? strlower(d) : d)
mata: st_numscalar("rq", any(strpos(r, q) :> 0)); st_numscalar("pq", any(strpos(p, q) :> 0)); st_numscalar("pd", any(strpos(p, d) :> 0))
mata: st_numscalar("rt", all((any(strpos(r, "1417") :> 0), any(strpos(r, "461") :> 0), any(strpos(r, "134") :> 0), any(strpos(r, "234") :> 0))))
assert rq == 1 & rt == 1 & pq == 1 & pd == 1

display as result "VALIDATION PASSED: 53_ch_13__claim1"
