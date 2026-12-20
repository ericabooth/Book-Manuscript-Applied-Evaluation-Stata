* ----------------------------------------------------------------------------
* Validation script 0444: 32_ch_14__claim4
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 348 (Chapter 8)
* Claim: margin note: 'A collinear covariate is left out of the distance after
* a printed note'; a doubled price column leaves the ranking and distances
* unchanged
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

* ==================== The block as printed =========================
sysuse auto, clear
gen price2 = 2*price
peerpick mpg price price2 weight, id(make) focal("Volvo 260") k(3)

* ==================== Checks on what the text says =================
return list
local t1 : word 1 of `r(peers)'
local t3 : word 3 of `r(peers)'
assert `"`t1'"' == "Peugeot 604" & `"`t3'"' == "Audi 5000"
assert strpos("`r(checks)'", "collinear") > 0
assert strpos(`"`r(checks_text)'"', "left out of the distance") > 0
quietly summarize pp_dist if pp_rank == 1
assert abs(r(mean) - 0.57) < 0.005
quietly summarize pp_dist if pp_rank == 3
assert abs(r(mean) - 1.01) < 0.005

display as result "VALIDATION PASSED: 32_ch_14__claim4"
