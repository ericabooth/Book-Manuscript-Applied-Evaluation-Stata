* ----------------------------------------------------------------------------
* Validation script 0494: 42_ch_06__ex5_rdbu_scheme
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 221 (Chapter 10)
* Variant: exercise 5: scheme(rdbu) in place of scheme(blues) changes the
* page's color scheme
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

* -- setup for this block
capture mkdir "$VALDIR/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "$VALDIR/data/chr_states_2025.csv", replace
copy "$BOOKROOT/code/data/chr_states_panel.csv" "$VALDIR/data/chr_states_panel.csv", replace

* ==================== The block as printed =========================
local DATA "`c(pwd)'/data"
local OUT  "`c(pwd)'/googlechart_charts"
capture mkdir "`OUT'"
import delimited using ///
    "`DATA'/chr_states_2025.csv", varnames(1) clear
googlechart uninsured, name(geo_code) type(geo)  ///
    georegion("US") georesolution("us-states")   ///
    scheme(rdbu)                                 ///
    download datatable downloadpos(below)         ///
    title("Uninsured rate by state, CHR 2025 release") ///
    note("Source: County Health Rankings & Roadmaps 2025.") ///
    width(960) height(560) noopen                 ///
    export("`OUT'/01_geo_uninsured.html")

* ==================== Checks on what the text says =================
mata: st_local("r", strofreal(sum(strpos(cat(st_local("OUT") + "/01_geo_uninsured.html"), `""scheme":"rdbu""') :> 0)))
display "r: `r'"
assert `r' > 0
mata: st_local("b", strofreal(sum(strpos(cat(st_local("OUT") + "/01_geo_uninsured.html"), `""scheme":"blues""') :> 0)))
display "b: `b'"
assert `b' == 0


display as result "VALIDATION PASSED: 42_ch_06__ex5_rdbu_scheme"
