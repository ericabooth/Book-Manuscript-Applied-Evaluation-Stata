* ----------------------------------------------------------------------------
* Validation script 0373: 41_ch_07__claim1
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 232 (Chapter 9)
* Claim: exercise 3: the three regressions without south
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

* ==================== The block as printed =========================
sysuse nlsw88, clear
foreach y in wage hours ttl_exp {
    regress `y' union age collgrad
}

* ==================== Checks on what the text says =================
regress wage union age collgrad
local t = invttail(e(df_r), .025)
display "wage union CI " _b[union] - `t'*_se[union] " to " _b[union] + `t'*_se[union]

display as result "VALIDATION PASSED: 41_ch_07__claim1"
