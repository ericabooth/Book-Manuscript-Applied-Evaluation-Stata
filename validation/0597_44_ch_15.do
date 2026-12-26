* ----------------------------------------------------------------------------
* Validation script 0597: 44_ch_15
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 549 (Chapter 12)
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
ssc install googlechart, replace
ssc install statashiny, replace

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
if "$clean" == "" global clean "`c(pwd)'/clean"
capture mkdir "$clean"
* Globals keep their values for the whole Stata session, so show the
* folders in use: if one points at an older copy of the project, reset it.
display as text "ch12_portal.do: folders in use: clean=$clean figures=$figures"
global portal "`c(pwd)'/site-portal"         // the one folder the client owns
capture mkdir "$portal"
global charts "$portal/charts"               // statashiny/googlechart HTML
capture mkdir "$charts"
global data    "$portal/data"                // inlined json the charts read
capture mkdir "$data"
global version "v1.3"                         // bump per delivery (see Sec. versioning)
clear
set seed 12
set obs 400
gen byte site = 1 + mod(_n - 1, 4)
label define site 1 "Urban North" 2 "Urban South" 3 "Rural East" 4 "Rural West"
label values site site
gen byte completed = runiform() < cond(site <= 2, .7, .5)
label var completed "Completed the program (0/1)"
save "$clean/sites.dta", replace
use "$clean/sites.dta", clear
collapse (mean) completed, by(site)
replace completed = 100*completed

* ==================== The block as printed =========================
* 3. INTERACTIVE: statashiny drill-down dashboard
use "$clean/sites.dta", clear
summarize completed, meanonly
local rate = round(100*r(mean), .1)
collapse (mean) completed, by(site)
replace completed = 100*completed
label variable completed "Completed (%)"
statashiny, title("Site Outcomes") replace
statashiny cards, output(val) ///
    label("Completion") suffix("%")
statashiny tbl, output(table) label("By site") ///
    vars(site completed)
statashiny, calc( ///
    "document.getElementById('cards').innerHTML = `rate';")
statashiny, build export("$charts/dashboard.html")

* ==================== Checks on what the text says =================
confirm file "$charts/dashboard.html"

display as result "VALIDATION PASSED: 44_ch_15"
