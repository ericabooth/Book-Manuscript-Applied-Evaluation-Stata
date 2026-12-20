* ----------------------------------------------------------------------------
* Validation script 0469: 41_ch_07__claim2
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 229 (Chapter 9)
* Claim: text: one do-file renders the coefficient plot three ways (slide,
* report, appendix) and exports coef_slide.png, coef_report.png, and
* coef_appendix.png in one run; the report render is the printed figure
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
* -- earlier block 41_ch_07 (41_ch09.tex:229)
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

* -- setup for this block
quietly estimates dir
local nout 0
foreach e in `r(names)' {
    if substr("`e'", 1, 2) == "m_" local ++nout
}
local tsize = cond(`nout' > 3, "small", "medium")
local figname = cond(`nout' > 3, "ch09_coefplot_exercise", "ch09_coefplot")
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
        title("`t`i''", size(`tsize')) name(p`i', replace) nodraw
}
graph combine p1 p2 p3, rows(1) iscale(*1.35) ///
    title("Union gap by outcome, NLSW 1988", size(large)) ///
    note("Points are OLS estimates of the union coefficient; caps are 95% CIs." ///
        "Controls: age, college, South. Each panel has its own scale.", size(medsmall)) ///
    graphregion(margin(l=2 r=6)) ysize(3.0) xsize(7.2)
graph export "$figures/`figname'.png", replace width(2400)
*--- (g) One figure, three renders --------------------------------------------*
* The estimates from (f) for a board slide, the report, and a technical
* appendix. Locals hold the options that differ, and one loop exports
* coef_slide.png, coef_report.png, and coef_appendix.png, so a rerun of the
* regressions regenerates all three together. The slide keeps the headline
* outcome, doubles the marker and label sizes, and puts the message in the
* title. The report render repeats (f) option for option. The appendix drops
* keep(union) and the fixed ticks so that analysts can audit the controls.
estimates restore m_wage
local msg : display %4.2f _b[union]
foreach r in slide report appendix {
    local outs  "wage hours ttl_exp"
    local keep  `"keep(union) coeflabels(union = "Union member")"'
    local ticks 1
    local marks ""
    local big   ""
    local ttl   "Union gap by outcome, NLSW 1988"
    local tsz   "large"
    local isc   "*1.35"
    local nt    `"note("Points are OLS estimates of the union coefficient; caps are 95% CIs." "Controls: age, college, South. Each panel has its own scale.", size(medsmall))"'
    local shape "ysize(3.0) xsize(7.2)"
    if "`r'" == "slide" {
        local outs  "wage"
        local marks "msize(*2)"
        local big   "xlabel(, labsize(*2)) ylabel(, labsize(*2))"
        local ttl   "Union members earn \$`msg' more per hour"
        local tsz   "large"
        local isc   "1"
        local nt    ""
        local shape "ysize(4.5) xsize(8)"
    }
    if "`r'" == "appendix" {
        local keep  ""
        local ticks 0
        local ttl   "Union gap by outcome, all coefficients, NLSW 1988"
        local nt    `"note("Points are OLS estimates; caps are 95% CIs. Every coefficient, the constant included.", size(medsmall))"'
    }
    local i 0
    local panels ""
    foreach y of local outs {
        local ++i
        local xl ""
        if `ticks' local xl "xlabel(`x`i'')"
        coefplot m_`y', `keep' ///
            xline(0, lpattern(dash) lcolor(gs8)) `xl' `big' ///
            msymbol(D) mcolor(navy) `marks' ciopts(recast(rcap) lcolor(navy)) ///
            title("`t`i''", size(medium)) name(`r'`i', replace) nodraw
        local panels "`panels' `r'`i'"
    }
    graph combine `panels', rows(1) iscale(`isc') ///
        title("`ttl'", size(`tsz')) `nt' ///
        graphregion(margin(l=2 r=6)) `shape' name(coef_`r', replace)
    graph export "$figures/coef_`r'.png", replace width(2400)
}
di "RENDERS_OK"

* ==================== The block as printed =========================
foreach r in slide report appendix {
    confirm file "$figures/coef_`r'.png"
}

* ==================== Checks on what the text says =================
* the report render is the printed figure, byte for byte
checksum "$figures/ch09_coefplot.png"
local _c0 = r(checksum)
local _l0 = r(filelen)
checksum "$figures/coef_report.png"
assert r(checksum) == `_c0' & r(filelen) == `_l0'
* the slide keeps the headline outcome and puts the message in the title
graph display coef_slide
graph export "_slide.svg", replace
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_slide.svg")', " "), `"Union members earn"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_slide.svg")', " "), `"0.91 more per hour"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_slide.svg")', " "), `"Wage (dollars per hour)"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_slide.svg")', " "), `"Hours per week"') == 0))
assert `_fh'
* doubled marker and label sizes
graph save slide1 "_s1.gph", replace
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_s1.gph")', " "), `"msize(*2)"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_s1.gph")', " "), `"labsize(*2)"') > 0))
assert `_fh'
* the appendix shows every coefficient, the controls included
graph display coef_appendix
graph export "_app.svg", replace
mata: st_local("_fh", strofreal(strpos(strlower(invtokens(cat("_app.svg")', " ")), `"college graduate"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(strlower(invtokens(cat("_app.svg")', " ")), `"age in current year"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("_app.svg")', " "), `"Hours per week"') > 0))
assert `_fh'

display as result "VALIDATION PASSED: 41_ch_07__claim2"
