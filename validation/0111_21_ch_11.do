* ----------------------------------------------------------------------------
* Validation script 0111: 21_ch_11
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 266 (Chapter 3)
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
if c(os) != "Windows" {
    capture mkdir "~/.local"
    capture mkdir "~/.local/share"
}
global figures "$VALDIR/figures"
capture mkdir "$figures"
local _ck : env CENSUSKEY
if `"$censuskey"' == "" global censuskey `"`_ck'"'
global API_TOKEN "test_token_123"
* -- earlier block 21_ch_08 (21_ch03.tex:217)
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
    else       append using "`master'"
    save "`master'", replace
}
use "`master'", clear
* -- earlier block 21_ch_09 (21_ch03.tex:241)
gen county = ""
replace county = "Travis (Austin)"     if area_fips == "48453"
replace county = "Harris (Houston)"    if area_fips == "48201"
replace county = "Dallas"              if area_fips == "48113"
replace county = "Bexar (San Antonio)" if area_fips == "48029"
replace county = "Tarrant (Ft. Worth)" if area_fips == "48439"
format avg_wkly_wage %9.0fc
gsort -avg_wkly_wage
list county month3_emplvl avg_wkly_wage, clean noobs abbreviate(13)

* ==================== The block as printed =========================
local src "Source: BLS Quarterly Census of Employment and Wages"
local src "`src' (public)."
graph hbar (asis) avg_wkly_wage, ///
    over(county, sort(1) descending label(labsize(small))) ///
    bar(1, color(navy)) ///
    blabel(bar, format(%9.0fc) size(small)) ///
    ytitle("Average weekly wage, private sector ($)", ///
        size(small)) ///
    title("Private-sector weekly wage, Texas metros, 2023 Q1", ///
        size(medium)) ///
    note("`src'", size(small)) ///
    graphregion(margin(l=2 r=6)) ysize(3.6) xsize(7.2) scale(1.5)
graph export "$figures/ch03_qcew_wages.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch03_qcew_wages.png"

display as result "VALIDATION PASSED: 21_ch_11"
