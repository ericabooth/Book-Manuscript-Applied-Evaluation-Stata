* ----------------------------------------------------------------------------
* Validation script 0371: 41_ch_07__as_read
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 232 (Chapter 9)
* Variant: reading order: the block follows the Likert block, whose data are
* in memory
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
* -- earlier block 41_ch_06 (41_ch09.tex:195)
clear
input byte item byte level byte share
1 1 18
1 2 20
1 3 14
1 4 34
1 5 14
2 1 33
2 2 31
2 3 16
2 4 15
2 5  5
3 1 22
3 2 26
3 3 20
3 4 26
3 5  6
end
label define item 1 `""K-12 investment is" "on the right track""' ///
                  2 `""Higher education" "is affordable""'        ///
                  3 `""Texas is prepared for" "its water needs""'
label values item item

* every item's shares must sum to 100 before any edge is computed
bysort item: egen total = total(share)
assert total == 100
drop total
* the chapter's block starts from this file
save "$clean/ch09_likert_input", replace
clear
use "$clean/ch09_likert_input", clear
bysort item (level): egen left = ///
    total(cond(level < 3, share,   ///
          cond(level == 3, share/2, 0)))
bysort item (level): gen hi = sum(share) - left
gen lo = hi - share
assert abs(lo + hi) < 1e-6 if level == 3

twoway ///
  (rbar lo hi item if level == 1, horizontal) ///
  (rbar lo hi item if level == 2, horizontal) ///
  (rbar lo hi item if level == 3, horizontal) ///
  (rbar lo hi item if level == 4, horizontal) ///
  (rbar lo hi item if level == 5, horizontal), ///
  xline(0) ylabel(1 2 3, valuelabel angle(0)) ///
  yscale(reverse) ///
  xlabel(-80 "80" -40 "40" 0 "0" 40 "40" 80 "80")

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

display as result "VALIDATION PASSED: 41_ch_07__as_read"
