* ----------------------------------------------------------------------------
* Validation script 0102: 21_ch_06__claim1
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 169 (Chapter 3)
* Claim: text: October 2025 arrives as a dash with footnote code X; Travis
* County is LAUCN484530000000003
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
ssc install webapi, replace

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

* ==================== The block as printed =========================
* The book calls the keyless BLS API (25 requests a day). If the
* environment variable BLSKEY holds a free v2 key, the same lines run
* against v2 with the key; otherwise they run exactly as printed.
local blskey : env BLSKEY
if `"`blskey'"' == "" {
local url "https://api.bls.gov/publicAPI/v1/timeseries/data/"
webapi post using "`url'", records("Results.series") ///
    body(`"{"seriesid":["LASST480000000000003","LAUCN484530000000003"],"startyear":"2025","endyear":"2025"}"') clear
}
else {
local url "https://api.bls.gov/publicAPI/v2/timeseries/data/"
webapi post using "`url'", records("Results.series") ///
    body(`"{"registrationkey":"`blskey'","seriesid":["LASST480000000000003","LAUCN484530000000003"],"startyear":"2025","endyear":"2025"}"') clear
}


* ==================== Checks on what the text says =================
assert _N == 2
assert seriesid[1] == "LASST480000000000003" & seriesid[2] == "LAUCN484530000000003"
local oct `"{"year":"2025","period":"M10","periodName":"October","value":"-","footnotes":[{"code":"X","text":"Data unavailable due to the 2025 lapse in appropriations."}]}"'
* the state series: October 2025 arrives as a dash with footnote code X
assert strpos(data[1], `"`oct'"') > 0
* Travis County's series answers with monthly values
assert ustrregexm(data[2], `""period":"M09","periodName":"September","value":"[0-9]+\.[0-9]""')

display as result "VALIDATION PASSED: 21_ch_06__claim1"
