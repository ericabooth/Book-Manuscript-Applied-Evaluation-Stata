* ----------------------------------------------------------------------------
* Validation script 0480: 42_ch_02__claim1
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 104 (Chapter 10)
* Claim: applied example: county wage map from the QCEW panel with
* id(area_fips) offline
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata 17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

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
* -- earlier block 42_ch_01 (42_ch10.tex:76)
local counties 48453 48201 48113 48029 48439 48141
tempfile master
local first 1
foreach fips of local counties {
  forvalues yr = 2019/2024 {
    forvalues q = 1/4 {
      local url ///
        "https://data.bls.gov/cew/data/api/`yr'/`q'/area/`fips'.csv"
      capture import delimited "`url'", ///
        clear varnames(1) stringcols(1 3)
      if _rc continue
      keep if own_code == 5 & industry_code == "10"
      keep area_fips year qtr avg_wkly_wage
      if `first' save "`master'", replace
      else       append using "`master'"
      save "`master'", replace
      local first 0
    }
  }
}

* -- setup for this block
gen county = ""
replace county = "Travis (Austin)"      if area_fips=="48453"
replace county = "Harris (Houston)"     if area_fips=="48201"
replace county = "Dallas"               if area_fips=="48113"
replace county = "Bexar (San Antonio)"  if area_fips=="48029"
replace county = "Tarrant (Ft. Worth)"  if area_fips=="48439"
replace county = "El Paso"              if area_fips=="48141"
* A county added to the counties local without a name line above keeps its
* FIPS code as its panel header.
replace county = area_fips if county == ""

* ==================== The block as printed =========================
gen tq = yq(year, qtr)
summarize tq, meanonly
keep if tq == r(max)
sparkta2 avg_wkly_wage, id(area_fips) name(county) ///
    type(choropleth) offline noopen export("qcew_map.html")

* ==================== Checks on what the text says =================
assert _N == 6
confirm string variable area_fips
confirm file qcew_map.html

display as result "VALIDATION PASSED: 42_ch_02__claim1"
