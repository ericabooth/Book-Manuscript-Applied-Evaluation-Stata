* ----------------------------------------------------------------------------
* Validation script 0164: 22_ch_10__claim1
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 294 (Chapter 4)
* Claim: margin: without R, importr tries Stata's Python integration with
* pyreadr and pyreadstat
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
ssc install importr, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* -- setup for this block
capture erase "$raw/partner_model_frame.Rdata"
local start "`c(pwd)'"
cd "$raw"
shell Rscript -e "partner_model_frame <- data.frame(id = 1:5, score = c(2.5, 3, 4.5, 1, 5), site = c('A','B','A','C','B')); save(partner_model_frame, file = 'partner_model_frame.Rdata')"
cd "`start'"

* ==================== The block as printed =========================
python: import os; os.environ["PATH"] = "/usr/bin:/bin:/usr/sbin:/sbin"
python: import shutil; from sfi import Macro; Macro.setLocal("rleft", "1" if shutil.which("Rscript") else "0")
capture python: import pyreadr, pyreadstat
local havepy = (_rc == 0)
log using "fallback.log", text replace name(fb)
capture noisily importr using "$raw/partner_model_frame.Rdata", clear
local rc = _rc
log close fb

* ==================== Checks on what the text says =================
mata: _L = cat("fallback.log")
mata: st_local("hitr", strofreal(any(strpos(_L, "Method: R bridge"))))
if `rleft' display "not checked here: an Rscript stays on the reduced PATH"
else if `havepy' {
    assert `hitr' == 0 & `rc' == 0 & _N == 5
    mata: st_local("hit", strofreal(any(strpos(_L, "Method: Python bridge (pyreadr)"))))
    assert `hit' == 1
}
else {
    assert `hitr' == 0 & `rc' == 198
    mata: st_local("hit", strofreal(any(strpos(_L, "Stata's Python integration, with pyreadr and pyreadstat"))))
    assert `hit' == 1
}

display as result "VALIDATION PASSED: 22_ch_10__claim1"
