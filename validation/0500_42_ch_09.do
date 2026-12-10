* ----------------------------------------------------------------------------
* Validation script 0500: 42_ch_09
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 319 (Chapter 10)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'googlechart needs Stata~17 or later' (googlechart box)"
    exit
}

* Packages this block uses, installed into the empty folder above
ssc install googlechart, replace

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
* -- earlier block 42_ch_06 (42_ch10.tex:221)
capture mkdir "$VALDIR/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "$VALDIR/data/chr_states_2025.csv", replace
copy "$BOOKROOT/code/data/chr_states_panel.csv" "$VALDIR/data/chr_states_panel.csv", replace
local DATA "`c(pwd)'/data"
local OUT  "`c(pwd)'/googlechart_charts"
capture mkdir "`OUT'"
import delimited using ///
    "`DATA'/chr_states_2025.csv", varnames(1) clear
googlechart uninsured, name(geo_code) type(geo)  ///
    georegion("US") georesolution("us-states")   ///
    scheme(blues)                                 ///
    download datatable downloadpos(below)         ///
    title("Uninsured rate by state, CHR 2025 release") ///
    note("Source: County Health Rankings & Roadmaps 2025.") ///
    width(960) height(560) noopen                 ///
    export("`OUT'/01_geo_uninsured.html")

* -- setup for this block
capture mkdir "$VALDIR/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "$VALDIR/data/chr_states_2025.csv", replace
copy "$BOOKROOT/code/data/chr_states_panel.csv" "$VALDIR/data/chr_states_panel.csv", replace
clear
input str90 q str18 response byte share
"Texas is on the right track investing in K-12 education" "Strongly disagree" 18
"Texas is on the right track investing in K-12 education" "Disagree"          20
"Texas is on the right track investing in K-12 education" "Neutral"           14
"Texas is on the right track investing in K-12 education" "Agree"             34
"Texas is on the right track investing in K-12 education" "Strongly agree"    14
"Higher education is affordable for most Texas families"  "Strongly disagree" 33
"Higher education is affordable for most Texas families"  "Disagree"          31
"Higher education is affordable for most Texas families"  "Neutral"           16
"Higher education is affordable for most Texas families"  "Agree"             15
"Higher education is affordable for most Texas families"  "Strongly agree"     5
"Texas is prepared for its 20-year water-supply needs"    "Strongly disagree" 22
"Texas is prepared for its 20-year water-supply needs"    "Disagree"          26
"Texas is prepared for its 20-year water-supply needs"    "Neutral"           20
"Texas is prepared for its 20-year water-supply needs"    "Agree"             26
"Texas is prepared for its 20-year water-supply needs"    "Strongly agree"     6
end

* ==================== The block as printed =========================
local lv "Strongly disagree|Disagree|Neutral"
local lv "`lv'|Agree|Strongly agree"
googlechart share, name(q) level(response)        ///
    type(divbar)                                  ///
    levelorder("`lv'")                            ///
    centerlevel(Neutral)                           ///
    download datatable downloadpos(below) ///
    title("Texans on state policy"                ///
          "(illustrative survey data)")            ///
    subtitle("Diverging stacked bar;"             ///
             "disagree left of zero, agree right") ///
    width(1040) height(420) noopen                ///
    export("`OUT'/06_divbar.html")

* ==================== Checks on what the text says =================
* audit 2026-12-09: the page names Neutral as the center level, and the
* installed googlechart is 0.1.8 or later
mata: st_local("_cl", strofreal(sum(strpos(cat(st_local("OUT") + "/06_divbar.html"), `""centerlevel":"Neutral""') :> 0)))
display "_cl: `_cl'"
assert `_cl' > 0
mata: st_local("_lo", strofreal(sum(strpos(cat(st_local("OUT") + "/06_divbar.html"), `""levelorder":"Strongly disagree|Disagree|Neutral|Agree|Strongly agree""') :> 0)))
display "_lo: `_lo'"
assert `_lo' > 0
findfile googlechart.ado
mata: _v = tokens(cat(st_global("r(fn)"))[1])
mata: assert(_v[2] == "googlechart")
mata: _n = strtoreal(tokens(subinstr(_v[3], "v", ""), "."))
mata: st_local("_gv", strofreal(10000 * _n[1] + 100 * _n[3] + _n[5]))
display "googlechart version code `_gv'"
assert `_gv' >= 108

confirm file "`OUT'/06_divbar.html"
assert _N == 15
which googlechart
mata: st_local("neu", strofreal(sum(strpos(cat(st_local("OUT") + "/06_divbar.html"), "Neutral") :> 0)))
assert `neu' > 0

display as result "VALIDATION PASSED: 42_ch_09"
