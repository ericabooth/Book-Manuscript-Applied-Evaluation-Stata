* ----------------------------------------------------------------------------
* Validation script 0665: 51_ch_24b__claim1
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 781 (Chapter 13)
* Claim: text: the later batch agrees on 16 of 20 notes, changed three, and
* returned no code for note 16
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

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}
* -- earlier block 51_ch_24a (51_ch13.tex:770)
* If SSC does not list driftcheck yet, install it from its repository
capture noisily ssc install driftcheck, all replace
if _rc {
    net install driftcheck, from("https://raw.githubusercontent.com/ericabooth/driftcheck-stata-public/main/") replace
    net get driftcheck, from("https://raw.githubusercontent.com/ericabooth/driftcheck-stata-public/main/") replace
}

* ==================== The block as printed =========================
import delimited using driftcheck_key.csv, clear
driftcheck freeze using notes_ref, note("checked")
import delimited using driftcheck_rerun.csv, clear
driftcheck labels barrier using notes_ref, id(id) minagree(0.95) nostop

* ==================== Checks on what the text says =================
assert r(same) == 16 & r(changed) == 3 & r(missing) == 1
assert abs(r(agree) - 0.80) < 1e-12 & abs(r(kappa) - 0.801) < 0.0005
assert abs(r(ac1) - 0.803) < 0.0005 & abs(r(agree_lb) - 0.584) < 0.0005 & abs(r(agree_ub) - 0.919) < 0.0005
count if missing(barrier)
assert r(N) == 1
assert missing(barrier) if id == 16

display as result "VALIDATION PASSED: 51_ch_24b__claim1"
