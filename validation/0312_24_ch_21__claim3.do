* ----------------------------------------------------------------------------
* Validation script 0312: 24_ch_21__claim3
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 518 (Chapter 6)
* Claim: text: sign lets you catch a tag that no longer matches the data;
* verify stops on changed data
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
ssc install datadictionary, replace
ssc install projectbuilder, replace
ssc install srctag, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_13 (24_ch06.tex:411)
capture mkdir "drop"
set seed 20260808
quietly {
    clear
    set obs 40
    generate int  id    = _n
    generate wage  = round(18 + 6 * runiform(), .01)
    generate hours = round(28 + 14 * runiform())
    export delimited using "drop/wages_2019.csv", replace
    replace wage  = round(wage  * 1.03, .01)
    replace hours = min(hours + 1, 40)
    export excel using "drop/wages_2020.xlsx", firstrow(variables) replace
    replace wage = round(wage * 1.04, .01)
    rename hours hrs_weekly            // the 2021 release renames the column
    save "drop/wages_2021.dta", replace
}
projectbuilder TWCwages, data("drop")                        ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)
* -- earlier block 24_ch_14 (24_ch06.tex:421)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
count if missing(hours)
* -- earlier block 24_ch_15 (24_ch06.tex:430)
tempname mh
file open `mh' using "renames.csv", write text replace
file write `mh' "oldname,newname,firstyear,lastyear" _n
file write `mh' "hrs_weekly,hours,2021,2021" _n
file close `mh'
type renames.csv
combineall using "TWCwages/02_cleaned/TWCwages_analytic",   ///
      cmethod(append) directory("TWCwages/01_raw/_converted") ///
      filetype(dta) map("renames.csv") replace
* -- earlier block 24_ch_16 (24_ch06.tex:458)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
srctag wage hours, agency(TWC) dataset(annual wage extract) vintage(2019-2021)
srctag id, source(assigned at intake) notes(stable across years)
srctag year, source(derived by combineall from the filenames)
srctag sign
save, replace
* -- earlier block 24_ch_17 (24_ch06.tex:470)
datadictionary, excel("TWCwages/_documentation/TWCwages_codebook.xlsx") replace
datadictionary, dofile("TWCwages/_code/310_relabel.do") replace
* -- earlier block 24_ch_18 (24_ch06.tex:480)
srcfind , all noreport saving("TWCwages/_documentation/lineage.dta", replace)
* the reviewer's fix: the four vintage rows name the quarters
preserve
use "TWCwages/_documentation/lineage.dta", clear
replace value = "2019q1-2021q4" ///
    if inlist(charname, "source_vintage", "src_vintage")
save "TWCwages/_documentation/lineage.dta", replace
restore
* -- earlier block 24_ch_19 (24_ch06.tex:494)
srctag apply using "TWCwages/_documentation/lineage.dta", replace
* -- earlier block 24_ch_20 (24_ch06.tex:506)
srctag sign
save, replace
datadictionary, excel("TWCwages/_documentation/TWCwages_codebook.xlsx") replace
datadictionary, dofile("TWCwages/_code/310_relabel.do") replace

* -- setup for this block
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
* The text says this block stops with r(459).
capture noisily {
replace wage = wage + 1 in 1
srctag verify
}
assert _rc == 459
global VAL_BLKRC = _rc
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
_vclaims "$VALDIR/block_output.log" "$VALDIR/0312_24_ch_21__claim3.claims.txt"
_return restore _vblock

display as result "VALIDATION PASSED: 24_ch_21__claim3"
