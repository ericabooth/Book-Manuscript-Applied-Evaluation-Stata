* ----------------------------------------------------------------------------
* Validation script 0100: 21_ch_06
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 169 (Chapter 3)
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
log using "$VALDIR/block_output.log", text replace name(vblock)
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

* keep the block's r() results for the checks below
_return hold _vblock
log close vblock

* ---- the messages the text quotes from this block's output ---------------
* Each line of the .claims.txt file beside this script is a string the text
* quotes from the block's output, and the log must contain each one. A line
* that ends in <EOL> must end a log line. On releases where the text says
* nlsw88 labels are lowercase, case is ignored; on releases before Stata 19,
* runs of spaces are compared as one space (older releases align columns
* differently).
capture program drop _vclaims
program define _vclaims
    args logf clf ci
    if "`ci'" == "" local ci 0
    mata: _vclaims(`"`logf'"', `"`clf'"', `ci')
end
mata:
void _vclaims(string scalar logf, string scalar clf, real scalar ci)
{
    string colvector L, N, C, miss
    string scalar c, sq
    real scalar i, j, ok, eol, older
    L = cat(logf)
    C = cat(clf)
    older = (st_numscalar("c(stata_version)") < 19)
    N = J(0, 1, "")
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 2) == "> " & rows(N)) N[rows(N)] = N[rows(N)] + substr(L[i], 3, .)
        else N = N \ L[i]
    }
    N = N \ L
    if (ci) N = strlower(N)
    miss = J(0, 1, "")
    for (i = 1; i <= rows(C); i++) {
        c = C[i]
        if (strtrim(c) == "") continue
        eol = (substr(c, -5, .) == "<EOL>")
        if (eol) c = substr(c, 1, strlen(c) - 5)
        if (ci) c = strlower(c)
        ok = 0
        for (j = 1; j <= rows(N) & !ok; j++) {
            if (eol) ok = (substr(strrtrim(N[j]), -strlen(strrtrim(c)), .) == strrtrim(c))
            else ok = (strpos(N[j], c) > 0)
            if (!ok & older) {
                sq = ustrregexra(strtrim(c), "\s+", " ")
                if (eol) ok = (substr(ustrregexra(strrtrim(N[j]), "\s+", " "), -strlen(sq), .) == sq)
                else ok = (strpos(ustrregexra(N[j], "\s+", " "), sq) > 0)
            }
        }
        if (!ok) miss = miss \ C[i]
    }
    printf("{txt}quoted messages: %f checked, %f not found in the log\n", rows(C), rows(miss))
    for (i = 1; i <= rows(miss); i++) printf("{err}  not in log: %s\n", miss[i])
    if (rows(miss)) exit(error(9))
}
end
_vclaims "$VALDIR/block_output.log" "$VALDIR/0100_21_ch_06.claims.txt"
_return restore _vblock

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
