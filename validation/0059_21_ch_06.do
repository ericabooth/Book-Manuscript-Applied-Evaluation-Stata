* ----------------------------------------------------------------------------
* Validation script 0059: 21_ch_06
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 170 (Chapter 3)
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
* Monthly unemployment rate, 2016-2025: Texas, California, New York.
local url "https://api.bls.gov/publicAPI/v1/timeseries/data/"
local yrs `""startyear":"2016","endyear":"2025""'
tempfile panel
clear
save "`panel'", emptyok
foreach s in 48 06 36 {
    local id "LASST`s'0000000000003"
    webapi post using "`url'", records("Results.series.0.data") ///
        body(`"{"seriesid":["`id'"],`yrs'}"') clear
    generate str2 statefips = "`s'"
    append using "`panel'"
    save "`panel'", replace
}
generate mdate = ym(year, real(substr(period, 2, 2)))
format mdate %tm
destring value, generate(urate) force
keep statefips mdate urate
order statefips mdate urate
sort mdate statefips
list if inlist(mdate, tm(2020m4), tm(2025m10)), sepby(mdate) ///
    noobs abbreviate(9)
}
else {
* Monthly unemployment rate, 2016-2025: Texas, California, New York.
local url "https://api.bls.gov/publicAPI/v2/timeseries/data/"
local yrs `""startyear":"2016","endyear":"2025""'
tempfile panel
clear
save "`panel'", emptyok
foreach s in 48 06 36 {
    local id "LASST`s'0000000000003"
    webapi post using "`url'", records("Results.series.0.data") ///
        body(`"{"registrationkey":"`blskey'","seriesid":["`id'"],`yrs'}"') clear
    generate str2 statefips = "`s'"
    append using "`panel'"
    save "`panel'", replace
}
generate mdate = ym(year, real(substr(period, 2, 2)))
format mdate %tm
destring value, generate(urate) force
keep statefips mdate urate
order statefips mdate urate
sort mdate statefips
list if inlist(mdate, tm(2020m4), tm(2025m10)), sepby(mdate) ///
    noobs abbreviate(9)
}


* ==================== Checks on what the text says =================
preserve
capture noisily {
foreach s in 48 06 {
    summarize urate if statefips == "`s'"
    summarize mdate if statefips == "`s'" & urate == r(max)
    assert r(min) == tm(2020m4)
}
summarize urate if statefips == "36"
summarize mdate if statefips == "36" & urate == r(max)
assert r(min) == tm(2020m5)
* prose claim (audit 2026-12-05): Text (corrected): "April 2020 shows the pandemic jump in all three states, although New York's rate peaked a month later"
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
assert _N == 360
count if missing(urate)
assert r(N) == 3
assert mdate == tm(2025m10) if missing(urate)

display as result "VALIDATION PASSED: 21_ch_06"
