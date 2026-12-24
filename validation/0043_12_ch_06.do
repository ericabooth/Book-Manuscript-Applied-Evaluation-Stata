* ----------------------------------------------------------------------------
* Validation script 0043: 12_ch_06
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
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
local demo "$VALDIR"
capture mkdir "`demo'/drop"
clear
input str12 dept double total_spend
"Health"      1250000
"Parks"        640000
"Libraries"    410000
"Transport"   2300000
end
gen int fy = 2024
export delimited using "`demo'/drop/budget_fy2024.csv", replace
replace fy = 2025
replace total_spend = round(total_spend*1.03)
export delimited using "`demo'/drop/budget_fy2025.csv", replace
clear

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0043_12_ch_06.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
preserve
capture noisily {
* the shared checks hold only when the block ran (pass 2 stops with r(602), as the text says)
if "$VAL_BLKRC" == "0" {
assert r(nraw) == 2 & r(nconverted) == 2 & r(rebuilt) == 0
local p "`r(path)'"
mata: st_numscalar("x", pathisabs(st_local("p")))
assert x == 1
foreach d in 01_raw 02_cleaned 03_output _code _documentation {
    mata: st_numscalar("x", direxists("CountyBudgets/`d'/_archive"))
    assert x == 1
}
confirm file "CountyBudgets/_documentation/index.do"
confirm file "CountyBudgets/_documentation/_runall.do"
* prose claim (audit 2026-12-05): Text: r(nraw) r(nconverted) r(rebuilt) r(path); every folder gets _archive
}
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
* check (audit 2026-12-09): what the text says the worked example built
local p "`r(path)'"
_return hold _zz06
preserve
capture noisily {
    * "convertanything turned each CSV into a .dta file under 01_raw/_converted/,
    * and combineall appended those into 02_cleaned/CountyBudgets_analytic.dta"
    foreach f in budget_fy2024 budget_fy2025 {
        confirm file "CountyBudgets/01_raw/`f'.csv"
        confirm file "CountyBudgets/01_raw/_converted/`f'.dta"
    }
    use "CountyBudgets/02_cleaned/CountyBudgets_analytic.dta", clear
    assert _N == 8
    confirm variable dept total_spend fy
    * "Every folder also gets an empty _archive/ subfolder, which projectbuilder
    * never writes to"
    foreach d in "" 01_raw/ 02_cleaned/ 03_output/ _code/ _documentation/ {
        local a "CountyBudgets/`d'_archive"
        mata: st_local("n", strofreal(rows(dir(st_local("a"), "files", "*")) + rows(dir(st_local("a"), "dirs", "*"))))
        assert `n' == 0
    }
    * 000_control.do "sets $root to the absolute path of the new folder in one
    * clearly commented line, derives every other path from it, and ends with
    * the run-all block"
    mata: C = cat("CountyBudgets/_code/000_control.do")
    mata: R = select(C, strpos(C, "global root ") :== 1)
    mata: st_local("nroot", strofreal(rows(R))); st_local("rootline", R[1])
    assert `nroot' == 1
    assert `"`rootline'"' == `"global root "`p'""'
    mata: Gl = select(C, (strpos(C, "global ") :== 1) :& (strpos(C, "global root ") :== 0))
    mata: st_local("ng", strofreal(rows(Gl))); st_local("nd", strofreal(sum(strpos(Gl, char(34) + char(36) + "root/") :> 0)))
    assert `ng' >= 5 & `nd' == `ng'
    mata: Ne = select(C, strtrim(C) :!= "")
    mata: k = select(1::rows(Ne), strpos(Ne, "local run_all 0") :== 1)
    mata: st_local("nk", strofreal(rows(k)))
    assert `nk' == 1
    * the block opens on the next line, its last brace closes on the last line of
    * the file, and it names the six stages in order (2.0.1 lists them one to a
    * line; 2.1.2 loops over them and times each one)
    mata: T = Ne[k[1] + 1 :: rows(Ne)]
    mata: st_local("opens", strofreal(strpos(T[1], "if ") == 1 & strpos(T[1], "run_all") > 0 & substr(strtrim(T[1]), -1) == char(123)))
    assert `opens' == 1
    mata: dep = runningsum((strlen(T) - strlen(subinstr(T, char(123), ""))) - (strlen(T) - strlen(subinstr(T, char(125), ""))))
    mata: st_local("closes", strofreal(dep[rows(T)] == 0 & all(dep[1 :: rows(T) - 1] :> 0)))
    assert `closes' == 1
    mata: at = strpos(J(6, 1, invtokens(T')), ("100_data_download" \ "200_data_management" \ "300_labels" \ "400_data_profiler" \ "500_aggregation" \ "600_analysis"))
    mata: st_local("order", strofreal(all(at :> 0) & at == sort(at, 1)))
    assert `order' == 1
}
local _zz_rc = _rc
restore
_return restore _zz06
if `_zz_rc' exit `_zz_rc' 
tempname f
file open `f' using "CountyBudgets/_code/000_control.do", read
local hit 0
file read `f' line
while r(eof) == 0 {
    if strpos(`"`macval(line)'"', "version 16.0") == 1 local hit 1
    file read `f' line
}
file close `f'
assert `hit'

display as result "VALIDATION PASSED: 12_ch_06"
