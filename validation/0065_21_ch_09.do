* ----------------------------------------------------------------------------
* Validation script 0065: 21_ch_09
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 242 (Chapter 3)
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
    else       append using "`master'"
    save "`master'", replace
}
use "`master'", clear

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

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
assert _N == 5
local wfmt : format avg_wkly_wage
assert "`wfmt'" == "%9.0fc"
assert !missing(avg_wkly_wage, month3_emplvl)
assert avg_wkly_wage >= avg_wkly_wage[_n+1] if _n < _N
assert county[1] == "Harris (Houston)" & county[_N] == "Bexar (San Antonio)"
assert inlist(county, "Harris (Houston)", "Travis (Austin)", "Dallas") if _n <= 3
assert inlist(county, "Tarrant (Ft. Worth)", "Bexar (San Antonio)") if _n >= 4
assert inrange(avg_wkly_wage[3] - avg_wkly_wage[4], 200, 999) & inrange(avg_wkly_wage[1] - avg_wkly_wage[5], 200, 999)
assert inrange(1 - avg_wkly_wage[4]/avg_wkly_wage[3], 0.23, 0.27) & inrange(1 - avg_wkly_wage[5]/avg_wkly_wage[1], 0.31, 0.35)
isid county
isid area_fips
* prose claim (R2-E5, 2026-12-08): Text: "sort the highest wage to the top. The extract has five rows"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 21_ch_09"
