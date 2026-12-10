* ----------------------------------------------------------------------------
* Validation script 0497: 42_ch_07__no_axis_titles
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 254 (Chapter 10)
* Variant: text: without xlabel() and ylabel() the axes print without titles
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
    "`DATA'/chr_states_panel.csv", varnames(1) clear
gen byte highunins = uninsured >= 10
label define hu 0 "Uninsured < 10%" 1 "Uninsured >= 10%"
label values highunins hu
googlechart child_poverty premature_death,       ///
    name(usps) over(highunins)                    ///
    sizevar(pct_rural) time(year) type(bubble)    ///
    tooltipvars(uninsured)                         ///
    download datatable downloadpos(below) ///
    title("Child poverty vs premature death"      ///
          "(press Play: 2016 to 2025)")            ///
    note("2024-2025 actual CHR releases;"         ///
         "2016-2023 simulated to demo Play.")     ///
    width(920) height(560) noopen                 ///
    export("`OUT'/04_bubble.html")

* ==================== Checks on what the text says =================
mata: st_local("x", strofreal(sum(strpos(cat(st_local("OUT") + "/04_bubble.html"), `""xlabel":"","ylabel":"""') :> 0)))
assert `x' > 0

display as result "VALIDATION PASSED: 42_ch_07__no_axis_titles"
