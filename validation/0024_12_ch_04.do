* ----------------------------------------------------------------------------
* Validation script 0024: 12_ch_04
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 149 (Chapter 2)
* Runs the block as printed, then checks the text's claims about it.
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
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
global code "$VALDIR/code"

* ==================== The block as printed =========================
local run_all 0     // flip to 1 to rebuild everything
if `run_all' {
    do "$code/100_ingest.do"
    do "$code/200_clean.do"
    do "$code/300_analyze.do"
    * ...on through 600_report, in order...
}

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
assert `run_all' == 0
capture confirm file `"$code/100_ingest.do"'
assert _rc != 0
mata: ckL = strtrim(cat(st_global("BOOKROOT") + "/code/00_control.do"))
mata: st_numscalar("ck_sw", sum(strpos(ckL, "local run_all 0") :== 1))
mata: st_numscalar("ck_if", sum(strpos(ckL, "if " + char(96) + "run_all" + char(39) + " {") :== 1))
assert scalar(ck_sw) == 1 & scalar(ck_if) == 1
mata: ckD = select(ckL, (strpos(ckL, "do " + char(34)) :> 0) :& (substr(ckL, 1, 1) :!= "*"))
mata: ckC = strtoreal(substr(ckD, strpos(ckD, "ch") :+ 2, 2))
mata: ckC = select(ckC, ckC :< .)
mata: st_numscalar("ck_n", rows(ckC))
mata: st_numscalar("ck_up", all(ckC[|2 \ rows(ckC)|] :>= ckC[|1 \ rows(ckC) - 1|]))
assert scalar(ck_n) >= 20 & scalar(ck_up) == 1
* prose claim (R2-E5, 2026-12-08): Text: "The companion 00_control.do uses the same switch to run the book's chapter do-files in order"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 12_ch_04"
