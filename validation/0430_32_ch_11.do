* ----------------------------------------------------------------------------
* Validation script 0430: 32_ch_11
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 314 (Chapter 8)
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
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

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
* -- earlier block 32_ch_10 (32_ch08.tex:305)
local gh "https://raw.githubusercontent.com/ericabooth"
net install peerpick, from("`gh'/peerpick-stata-public/main/") replace
net get peerpick, from("`gh'/peerpick-stata-public/main/") replace

* ==================== The block as printed =========================
use tx_counties, clear
peerpick pov lpop hisp medage, id(fips5) focal(48479) ///
    name(county_name) strata(metro) k(10) outcome(unins)

* ==================== Checks on what the text says =================
return list
matrix B = r(balance)
matrix list B
assert r(k) == 10
assert abs(r(focal_y) - 36.2) < 0.05
assert abs(r(peer_y) - 29.4) < 0.05
assert abs(r(gap) - 6.8) < 0.05
assert abs(r(lb) - 2.6) < 0.05
assert abs(r(ub) - 10.9) < 0.05
assert abs(B[rownumb(B, "hisp"), colnumb(B, "stddiff")] + 1.07) < 0.005
preserve
gsort -hisp
list fips5 county_name hisp border if metro == 1 in 1/40, noobs
keep if metro == 1 & fips5 != "48479"
gsort -hisp
assert inlist(fips5[1], "48061", "48141", "48215", "48323")
assert inlist(fips5[2], "48061", "48141", "48215", "48323")
assert inlist(fips5[3], "48061", "48141", "48215", "48323")
assert inlist(fips5[4], "48061", "48141", "48215", "48323")
assert border == 1 in 1/4
assert hisp[5] < hisp[4] - 10
restore

display as result "VALIDATION PASSED: 32_ch_11"
