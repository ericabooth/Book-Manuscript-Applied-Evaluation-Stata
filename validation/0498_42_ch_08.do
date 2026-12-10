* ----------------------------------------------------------------------------
* Validation script 0498: 42_ch_08
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 290 (Chapter 10)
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

* ==================== The block as printed =========================
import delimited using ///
    "`DATA'/chr_states_2025.csv", varnames(1) clear
googlechart, type(table)                          ///
    tooltipvars(state uninsured median_income     ///
                premature_death obesity           ///
                child_poverty unemployment        ///
                pct_rural)                         ///
    tablesearch tableheadersticky                 ///
    download datatable downloadpos(below) ///
    title("2025 County Health Rankings:"          ///
          "state measures (searchable)")           ///
    width(980) height(460) noopen                 ///
    export("`OUT'/05_table.html")

* ==================== Checks on what the text says =================
* audit 2026-12-09: tablesearch and tableheadersticky reach the page config
mata: st_local("_ts", strofreal(sum(strpos(cat(st_local("OUT") + "/05_table.html"), `""table_search":1"') :> 0)))
display "_ts: `_ts'"
assert `_ts' > 0
mata: st_local("_tk", strofreal(sum(strpos(cat(st_local("OUT") + "/05_table.html"), `""table_sticky":1"') :> 0)))
display "_tk: `_tk'"
assert `_tk' > 0

confirm file "`OUT'/05_table.html"
assert _N == 51
mata: L = cat(st_local("OUT") + "/05_table.html")
mata: st_local("dflt", strofreal(sum(strpos(L, "meta.table_pagesize : 25") :> 0)))
mata: st_local("set", strofreal(sum(strpos(L, `""table_pagesize":"') :> 0)))
display "default page size 25: `dflt'; explicit page size: `set'"
assert `dflt' > 0 & `set' == 0 & ceil(_N/25) == 3

display as result "VALIDATION PASSED: 42_ch_08"
