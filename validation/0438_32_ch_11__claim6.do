* ----------------------------------------------------------------------------
* Validation script 0438: 32_ch_11__claim6
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 312 (Chapter 8)
* Claim: text: prune(outliers) removes the outliers, prune(size(pop 10000))
* removes counties under 10,000; each rule's count is on the units line and in
* r(status); ledger() writes one row per county with its status and the reason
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
* -- earlier block 32_ch_10 (32_ch08.tex:305)
* If SSC does not list peerpick yet, install it from its repository
capture noisily ssc install peerpick, all replace
if _rc {
    net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
    net get peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
}

* ==================== The block as printed =========================
use tx_counties, clear
peerpick pov lpop hisp medage, id(fips5) focal(48479) ///
    name(county_name) strata(metro) k(10) outcome(unins) ///
    prune(size(pop 10000) outliers) ledger(webb_peers.csv, replace)

* ==================== Checks on what the text says =================
matrix St = r(status)
matrix list St
assert St[rownumb(St, "outlier"), 1] == r(pruned_outlier)
assert St[rownumb(St, "size"), 1] == r(pruned_size)
local ns = r(N_scope)
import delimited using webb_peers.csv, clear varnames(1)
assert _N == `ns'
confirm variable pp_status pp_reason

display as result "VALIDATION PASSED: 32_ch_11__claim6"
