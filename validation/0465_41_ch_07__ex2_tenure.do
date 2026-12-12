* ----------------------------------------------------------------------------
* Validation script 0465: 41_ch_07__ex2_tenure
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 229 (Chapter 9)
* Variant: exercise 2: tenure as a fourth outcome in both loops, t4/x4 locals,
* p4 in graph combine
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
foreach y in wage hours ttl_exp tenure {
    regress `y' union age collgrad south
    estimates store m_`y'
}
local t1 "Wage (dollars per hour)"
local t2 "Hours per week"
local t3 "Experience (years)"
local x1 "0(.5)1.5"
local x2 "0(1)3"
local x3 "0(.5)1"
local t4 "Tenure (years)"
local x4 "0(.5)1.5"
local i 0
foreach y in wage hours ttl_exp tenure {
    local ++i
    coefplot m_`y', keep(union) coeflabels(union = "Union member") ///
        xline(0, lpattern(dash) lcolor(gs8)) xlabel(`x`i'') ///
        msymbol(D) mcolor(navy) ciopts(recast(rcap) lcolor(navy)) ///
        title("`t`i''", size(medium)) name(p`i', replace) nodraw
}
graph combine p1 p2 p3 p4, rows(1)

* ==================== Checks on what the text says =================
graph describe Graph
estimates restore m_tenure
local t = invttail(e(df_r), .025)
display "tenure union " _b[union] " CI " _b[union] - `t'*_se[union] " to " _b[union] + `t'*_se[union]

display as result "VALIDATION PASSED: 41_ch_07__ex2_tenure"
