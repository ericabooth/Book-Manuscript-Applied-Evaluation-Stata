* ----------------------------------------------------------------------------
* Validation script 0431: 32_ch_10
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 305 (Chapter 8)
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
* If SSC does not list peerpick yet, install it from its repository
capture noisily ssc install peerpick, all replace
if _rc {
    net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
    net get peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
}

* ==================== Checks on what the text says =================
foreach f in tx_counties.dta tx_county_panel.dta us_states.dta peerpick_examples.do peerpick_test01_methods.do peerpick_test02_panel_subcommands.do peerpick_test03_regressions.do peerpick_test04_v020.do peerpick_test05_pruning.do peerpick_test06_v021.do peerpick_test07_v030.do peerpick_test08_matches.do peerpick_test09_validate.do peerpick_runall.do peer_simulator.html {
    confirm file "`f'"
}
quietly findfile peerpick.ado
mata: st_local("_l1", cat(st_global("r(fn)"))[1])
assert strpos(`"`_l1'"', "version 0.3.0 ") > 0 & strpos(`"`_l1'"', "24dec2026") > 0
confirm file tx_counties.dta
preserve
use tx_counties, clear
assert _N == 254
describe
capture confirm numeric variable fips5
if _rc quietly summarize unins if fips5 == "48479"
else quietly summarize unins if fips5 == 48479
assert abs(r(mean) - 36.2) < 0.05
restore

display as result "VALIDATION PASSED: 32_ch_10"
