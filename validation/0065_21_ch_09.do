* ----------------------------------------------------------------------------
* Validation script 0065: 21_ch_09
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 242 (Chapter 3)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
capture mkdir "~/.local"
capture mkdir "~/.local/share"
global figures "$VALDIR/figures"
capture mkdir "$figures"
local _ck : env CENSUSKEY
if `"$censuskey"' == "" global censuskey `"`_ck'"'
global API_TOKEN "test_token_123"
* -- earlier block 21_ch_08 (21_ch03.tex:218)
* Travis, Harris, Dallas, Bexar, Tarrant:
local counties 48453 48201 48113 48029 48439
local base "https://data.bls.gov/cew/data/api/2023/1/area"
tempfile master
local first 1
foreach fips of local counties {
    import delimited ///
        "`base'/`fips'.csv", ///
        clear varnames(1) stringcols(1 3)
    keep if own_code == 5 & industry_code == "10"
    keep area_fips avg_wkly_wage month3_emplvl
    if `first' local first 0
    else       append using `master'
    save `master', replace
}
use `master', clear

* ==================== The block as printed =========================
gen county = ""
replace county = "Travis (Austin)"     if area_fips == "48453"
replace county = "Harris (Houston)"    if area_fips == "48201"
replace county = "Dallas"              if area_fips == "48113"
replace county = "Bexar (San Antonio)" if area_fips == "48029"
replace county = "Tarrant (Ft. Worth)" if area_fips == "48439"
format avg_wkly_wage %9.0fc
gsort -avg_wkly_wage
list county month3_emplvl avg_wkly_wage, clean noobs abbreviate(13)

display as result "VALIDATION PASSED: 21_ch_09"
