* ----------------------------------------------------------------------------
* Validation script 0461: 41_ch_06
* Book: LaTeXBookCode/src/chapters/41_ch09.tex, line 192 (Chapter 9)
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
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* -- setup for this block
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

* ==================== The block as printed =========================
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

* ==================== Checks on what the text says =================
local _l1 : label item 1
local _l2 : label item 2
local _l3 : label item 3
assert strpos(`"`_l1'"', "K-12") > 0
assert strpos(`"`_l2'"', "Higher education") > 0 & strpos(`"`_l2'"', "affordable") > 0
assert strpos(`"`_l3'"', "water") > 0
bysort item: egen agr = total(cond(level > 3, share, 0))
bysort item: egen dis = total(cond(level < 3, share, 0))
assert agr == 48 & dis == 38 if item == 1
assert agr == 20 & dis == 64 if item == 2
assert agr < dis if item == 3
bysort item: egen minlo = min(lo)
quietly summarize minlo
assert minlo == r(min) if item == 2
assert minlo > r(min) if item != 2
drop agr dis minlo

display as result "VALIDATION PASSED: 41_ch_06"
