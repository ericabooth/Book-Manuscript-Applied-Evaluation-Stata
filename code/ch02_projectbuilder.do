*==============================================================================*
* ch02_projectbuilder.do  --  Chapter 2: scaffolding a project in one command
* Applied Program Evaluation Using Stata  (Booth & Teas)
*
* projectbuilder builds the folder tree, the numbered do-file pipeline, and a
* documentation site for a data project. It supports the two ways a project
* actually starts:
*
*   METHOD A  the data already exists (a folder of files, or a source URL)
*   METHOD B  scaffold now, data later; rerun with -rebuild- on every refresh
*
* Everything below runs offline on synthetic files made from sysuse auto.
* Nothing here needs a key or a network.
*
* Install once (projectbuilder is on SSC as of 2026-07):
*   ssc install projectbuilder
* Optional, and used automatically when present (each step degrades gracefully):
*   ssc install combineall
*   ssc install convertanything
*   ssc install descsave                       // Excel codebook in 300_labels.do
*==============================================================================*
version 18
clear all
set more off
set seed 20260707

*--- A sandbox to build in; everything below stays inside it -----------------*
* Built in Stata's own temporary directory so this file never leaves anything
* in your project folder, and cleared first so the file is rerunnable:
* -projectbuilder- refuses to overwrite an existing project (error 602), which
* is the guard Chapter 2 describes, so a leftover demo would stop a second run.
local demo "`c(tmpdir)'/projectbuilder_demo"
* direxists() works on every OS; confirm file "dir/." fails on Windows.
mata: st_local("isdir", strofreal(direxists(st_local("demo"))))
if `isdir' {
    if lower("`c(os)'") == "windows" {
        local wdemo : subinstr local demo "/" "\", all   // cmd reads / as a switch
        shell rmdir /s /q "`wdemo'"
    }
    else shell rm -rf "`demo'"
}
capture mkdir "`demo'"
cd "`demo'"

*==============================================================================*
* THE BOOK'S WORKED EXAMPLE (Section "A worked example: the folder of
* spreadsheets a partner sent") -- the exact call printed in Chapter 2.
*------------------------------------------------------------------------------*
* Two synthetic county-budget CSVs, one per fiscal year, in a folder called
* drop/ inside the working directory. data("drop") is read relative to it.
*==============================================================================*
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
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)
return list

*==============================================================================*
* METHOD A -- the data already exists on disk
*------------------------------------------------------------------------------*
* A partner drops a folder of yearly CSVs on you. Point projectbuilder at it:
* it copies them into 01_raw/, converts them to .dta in 01_raw/_converted/
* (convertanything), appends them into 02_cleaned/ (combineall), and writes the
* documentation site. One command, and the project is real.
*==============================================================================*
capture mkdir "`demo'/incoming"
sysuse auto, clear
keep make price mpg weight foreign
export delimited using "`demo'/incoming/cars_2019.csv", replace
replace price = round(price*1.04)
export delimited using "`demo'/incoming/cars_2020.csv", replace

projectbuilder CarPrices,                                        ///
    data("`demo'/incoming")                                      ///
    description("Dealer price extracts, one file per model year") ///
    topic("prices, vehicles") publicfacing(unsure)               ///
    timeline("annual, each October")                             ///
    outcomes(price) over(foreign)                                ///
    descsave

display as result "Method A: raw files = " r(nraw) ///
    "; converted = " r(nconverted) "; project at " r(path)

*==============================================================================*
* METHOD B -- scaffold now, data later, rebuild on every refresh
*------------------------------------------------------------------------------*
* More often you open the project before the agency sends anything. Scaffold
* the empty shell, put the request in motion, and when the files land you drop
* them into 01_raw/ and rerun with -rebuild-. That single command re-converts,
* re-appends, and regenerates the docs. Every quarterly refresh is one rebuild.
*==============================================================================*
projectbuilder VendorFeed,                                       ///
    description("Monthly vendor extract; agency emails the file") ///
    url("https://example.gov/vendor/monthly.csv")                ///
    topic("procurement") publicfacing(no) timeline("monthly")

display as result "Method B: scaffolded empty, raw files = " r(nraw)

* ... weeks pass; the first extract arrives. Drop it into 01_raw/ ...
sysuse auto, clear
keep make price mpg
export delimited using "`demo'/VendorFeed/01_raw/vendor_2026m01.csv", replace

* ... and rebuild. Nothing you edited in _code/ is touched.
projectbuilder VendorFeed, rebuild
display as result "Method B after 1st drop: raw = " r(nraw) ///
    "; rebuilt = " r(rebuilt)

* Next month's file is just another drop and another rebuild.
sysuse auto, clear
keep make price mpg
replace price = round(price*1.02)
export delimited using "`demo'/VendorFeed/01_raw/vendor_2026m02.csv", replace
projectbuilder VendorFeed, rebuild
display as result "Method B after 2nd drop: raw = " r(nraw)

*--- What you get either way --------------------------------------------------*
* 01_raw/            the files exactly as they arrived, never edited
* 01_raw/_converted/ one .dta per raw file (convertanything)
* 02_cleaned/        the appended analytic file (combineall)
* _code/             000_control.do + the numbered 100..600 pipeline
* _documentation/    Readme.md and website/index.html, stamped and rebuilt
*
* The generated 300_labels.do is where documentation earns its keep: with
* descsave it exports an Excel codebook, and its commented-out srctag/srcfind
* block, once switched on, tags each variable with
* the raw file it came from, so a year from now you can answer "where did this
* number come from?" without opening a single spreadsheet.

display as result "Done. Open " ///
    "`demo'/VendorFeed/_documentation/website/index.html"
