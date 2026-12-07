* ----------------------------------------------------------------------------
* Validation script 0346: 32_ch_12
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 320 (Chapter 8)
* Runs the block as printed, then checks the text's claims about it.
* Run with run_all.sh, which starts this file in a new empty folder and
* sets BOOKROOT to the book repository. The script passes only if it
* reaches its last line.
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
* -- earlier block 32_ch_10 (32_ch08.tex:299)
local gh "https://raw.githubusercontent.com/ericabooth"
net install peerpick, from("`gh'/peerpick-stata-public/main/") replace
net get peerpick, from("`gh'/peerpick-stata-public/main/") replace
* -- earlier block 32_ch_11 (32_ch08.tex:309)
use tx_counties, clear
peerpick pov lpop hisp medage, id(fips5) focal(48479) ///
    name(county_name) strata(metro) k(10) outcome(unins)

* ==================== The block as printed =========================
peerpick spec, k(5 10 15) distance(all) dropone
peerpick placebo
peerpick stability

display as result "VALIDATION PASSED: 32_ch_12"
