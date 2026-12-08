* ----------------------------------------------------------------------------
* Validation script 0370: 41_ch_07
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 232 (Chapter 9)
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

* Packages this block uses, installed into the empty folder above
ssc install coefplot, replace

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
    regress `y' union age collgrad south
    estimates store m_`y'
}
local t1 "Wage (dollars per hour)"
local t2 "Hours per week"
local t3 "Experience (years)"
local x1 "0(.5)1.5"
local x2 "0(1)3"
local x3 "0(.5)1"
local i 0
foreach y in wage hours ttl_exp {
    local ++i
    coefplot m_`y', keep(union) coeflabels(union = "Union member") ///
        xline(0, lpattern(dash) lcolor(gs8)) xlabel(`x`i'') ///
        msymbol(D) mcolor(navy) ciopts(recast(rcap) lcolor(navy)) ///
        title("`t`i''", size(medium)) name(p`i', replace) nodraw
}
graph combine p1 p2 p3, rows(1)

* ==================== Checks on what the text says =================
graph describe Graph
estimates restore m_wage
local t = invttail(e(df_r), .025)
assert abs(_b[union] - 0.91) < 0.005 & _b[union] - `t'*_se[union] > 0
estimates restore m_hours
local t = invttail(e(df_r), .025)
assert abs(_b[union] - 1.5) < 0.05 & _b[union] - `t'*_se[union] > 0
estimates restore m_ttl_exp
local t = invttail(e(df_r), .025)
assert abs(_b[union] - 0.5) < 0.05
assert abs(_b[union] - `t'*_se[union] + 0.02) < 0.005
assert abs(_b[union] + `t'*_se[union] - 0.96) < 0.005

display as result "VALIDATION PASSED: 41_ch_07"
