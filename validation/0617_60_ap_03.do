* ----------------------------------------------------------------------------
* Validation script 0617: 60_ap_03
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 103 (Appendices)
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

* -- setup for this block
cd "$BOOKROOT/code"

* ==================== The block as printed =========================
foreach t in reachcheck surveypull nonresponse loebias ///
    surveytracker likertscale ai_privacy_gate llmsieve ///
    faircheck rawsweep {
    adopath ++ "`c(pwd)'/`t'"
}

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* each of the ten folders is on the ado-path, and Stata finds each command and its help file there
foreach t in reachcheck surveypull nonresponse loebias surveytracker likertscale ai_privacy_gate llmsieve faircheck rawsweep {
    assert strpos(c(adopath), `"`c(pwd)'/`t'"') > 0
    foreach x in ado sthlp {
        quietly findfile `t'.`x'
        assert strpos(subinstr(`"`r(fn)'"', "\", "/", .), "/code/`t'/`t'.`x'") > 0
    }
}
* the same loop is in 00_control.do
mata: L = ustrtrim(cat(st_global("BOOKROOT") + "/code/00_control.do"))
mata: st_numscalar("v_loop", anyof(L, "adopath ++ " + char(34) + char(96) + "c(pwd)'/" + char(96) + "t'" + char(34)) + any(strpos(L, "foreach t in reachcheck surveypull nonresponse loebias") :== 1) + any(strpos(L, "surveytracker likertscale ai_privacy_gate llmsieve") :== 1) + any(strpos(L, "faircheck rawsweep") :== 1))
assert scalar(v_loop) == 4
* prose claim (R2-E5, 2026-12-08): Text: "Stata finds it once that subfolder is on the ado-path"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
foreach t in reachcheck surveypull nonresponse loebias surveytracker likertscale ai_privacy_gate llmsieve faircheck rawsweep {
    which `t'
}
cd "$VALDIR"

display as result "VALIDATION PASSED: 60_ap_03"
