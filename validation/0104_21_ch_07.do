* ----------------------------------------------------------------------------
* Validation script 0104: 21_ch_07
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 197 (Chapter 3)
* Printed output: reruns the block that prints it (21_ch_06, 21_ch03.tex:169)
* and compares every printed line with the log.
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

* Compare the printed output with this run's log: every printed line, with
* runs of spaces collapsed, must appear in the log. A printed ".../" stands
* for the start of a path the book shortens. Rule lines (---, +--+) are not
* compared, nor is the book's "(output omitted)" marker. A printed r(#);
* line is checked against the return code.
* A printed line that is one number, such as 24, must match a whole number
* in the log: 124 or 24.5 does not count as a match.
* A date and time such as 26 Nov 2026 08:15:28 matches any date and time,
* because it records when the book's run happened.
* On releases before Stata 19, a printed line with no digits that is not in
* the log is reported as a header laid out differently, not as a failure
* (the book says older releases lay out some table headers differently).
* On those releases case is ignored, and Coef. matches Coefficient and Ho:
* matches H0:, the older spellings of the same column titles.
capture program drop _vcompare
program define _vcompare
    args logf expf rc ci
    if "`ci'" == "" local ci 0
    mata: _vcompare(`"`logf'"', `"`expf'"', `rc', `ci')
end
mata:
string scalar _vnorm(string scalar s)
{
    string scalar t
    t = ustrregexra(s, "\s*\b[0-9]{1,2} (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) [0-9]{4},? [0-9]{2}:[0-9]{2}(:[0-9]{2})?", "<time>")
    return(strtrim(ustrregexra(t, "\s+", " ")))
}
string scalar _vold(string scalar s)
{
    string scalar t
    t = ustrregexra(strlower(s), "\bcoefficient\b", "coef.")
    return(ustrregexra(t, "\bho:", "h0:"))
}
real scalar _vnum(string scalar hay, string scalar n)
{
    real scalar p, q, k
    string scalar b, a
    k = strlen(n)
    q = 0
    p = strpos(hay, n)
    while (p > 0) {
        b = (q + p > 1 ? substr(hay, q + p - 1, 1) : " ")
        a = substr(hay, q + p + k, 1)
        if (!ustrregexm(b, "[0-9.-]") & !ustrregexm(a, "^[0-9]$") & !(a == "." & ustrregexm(substr(hay, q + p + k + 1, 1), "^[0-9]$"))) return(1)
        q = q + p
        p = strpos(substr(hay, q + 1, .), n)
    }
    return(0)
}
void _vcompare(string scalar logf, string scalar expf, real scalar rc, real scalar ci)
{
    string colvector L, E, N, miss, hdr
    string scalar all, n, m
    string rowvector pc
    real scalar i, j, k, p, ok, nchk, older
    L = cat(logf)
    E = cat(expf)
    if (ci) {
        L = strlower(L)
        E = strlower(E)
    }
    N = J(0, 1, "")
    all = ""
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 2) == "> " & rows(N)) {
            N[rows(N)] = N[rows(N)] + substr(L[i], 3, .)
            all = all + substr(L[i], 3, .)
        }
        else {
            N = N \ L[i]
            all = all + " " + L[i]
        }
    }
    N = N \ L
    for (i = 1; i <= rows(N); i++) N[i] = _vnorm(N[i])
    all = _vnorm(all)
    miss = J(0, 1, "")
    hdr = J(0, 1, "")
    older = (st_numscalar("c(stata_version)") < 19)
    if (older) {
        for (i = 1; i <= rows(N); i++) N[i] = _vold(N[i])
        all = _vold(all)
    }
    nchk = 0
    for (i = 1; i <= rows(E); i++) {
        n = _vnorm(E[i])
        if (n == "" | ustrregexm(n, "^[-+|=\s.]*$")) continue
        if (n == "(output omitted)") continue
        if (ustrregexm(n, "^r\(([0-9]+)\);$")) {
            if (strtoreal(ustrregexs(1)) != rc) miss = miss \ (n + "   (return code was " + strofreal(rc) + ")")
            continue
        }
        nchk++
        if (older) n = _vold(n)
        if (ustrregexm(n, "^[-+]?[0-9][0-9,]*([.][0-9]+)?%?$")) ok = anyof(N, n) | _vnum(all, n)
        else ok = anyof(N, n) | strpos(all, n) > 0
        if (!ok & strpos(n, ".../")) {
            pc = tokens(subinstr(n, ".../", char(1)), char(1))
            pc = select(pc, pc :!= char(1))
            for (j = 1; j <= rows(N) & !ok; j++) {
                p = 1
                ok = 1
                for (k = 1; k <= cols(pc); k++) {
                    m = substr(N[j], p, .)
                    if (strpos(m, pc[k]) == 0) {
                        ok = 0
                        break
                    }
                    p = p + strpos(m, pc[k]) + strlen(pc[k]) - 1
                }
            }
        }
        if (!ok & older & !ustrregexm(n, "[0-9]")) {
            hdr = hdr \ n
            continue
        }
        if (!ok) miss = miss \ n
    }
    for (i = 1; i <= rows(hdr); i++) printf("{txt}  header line laid out differently on this older release: %s\n", hdr[i])
    printf("{txt}printed output: %f lines compared, %f not found in the log\n", nchk, rows(miss))
    for (i = 1; i <= rows(miss); i++) printf("{err}  not in log: %s\n", miss[i])
    if (rows(miss)) exit(error(9))
}
end
* The printed output is in 0104_21_ch_07.expected.txt
_vcompare "$VALDIR/block_output.log" "$VALDIR/0104_21_ch_07.expected.txt" $VAL_BLKRC
_return restore _vblock

display as result "VALIDATION PASSED: 21_ch_07"
