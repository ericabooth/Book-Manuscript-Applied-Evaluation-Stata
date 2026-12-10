* ----------------------------------------------------------------------------
* Validation script 0047: 12_ch_06__claim3
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
* Claim: text and figure: with nothing, an empty scaffold that a later rebuild
* fills; with a URL, the address is recorded and fetched into 01_raw/ when it
* answers, written into 100_data_download.do when it does not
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
capture program drop _zz_countline
program define _zz_countline, rclass
    args file text
    tempname f
    local n 0
    file open `f' using `"`file'"', read
    file read `f' line
    while r(eof) == 0 {
        if `"`macval(line)'"' == `"`macval(text)'"' local ++n
        file read `f' line
    }
    file close `f'
    return scalar n = `n'
end


* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
projectbuilder Shell
assert r(nraw) == 0
capture confirm file "Shell/02_cleaned/Shell_analytic.dta"
assert _rc != 0
projectbuilder VendorFeed, url("https://data.agency.example/monthly.csv")
assert r(nraw) == 0
projectbuilder LiveFeed, url("http://127.0.0.1:8765/v1/echo")
assert r(nraw) == 1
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0047_12_ch_06__claim3.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
* the empty shell: every folder and the whole _code pipeline
foreach d in 01_raw 01_raw/_converted 02_cleaned 03_output _code _documentation _archive {
    mata: st_local("ok", strofreal(direxists("Shell/`d'")))
    assert `ok'
}
foreach s in 000_control 100_data_download 200_data_management 300_labels 400_data_profiler 500_aggregation 600_analysis {
    confirm file "Shell/_code/`s'.do"
}
* the unreachable address is recorded as a fetch to run later
_zz_countline "VendorFeed/_code/100_data_download.do" `"capture copy "https://data.agency.example/monthly.csv" "\$raw/monthly.csv", replace"'
assert r(n) == 1
* the address that answers is fetched into 01_raw/
confirm file "LiveFeed/01_raw/echo"
* later data and one rebuild fill the empty shell
preserve
clear
input str12 dept double total_spend
"Health" 1250000
"Parks" 640000
end
export delimited using "Shell/01_raw/budget_fy2026.csv", replace
restore
projectbuilder Shell, rebuild
assert r(nraw) == 1 & r(nconverted) == 1 & r(rebuilt) == 1
confirm file "Shell/02_cleaned/Shell_analytic.dta"

display as result "VALIDATION PASSED: 12_ch_06__claim3"
