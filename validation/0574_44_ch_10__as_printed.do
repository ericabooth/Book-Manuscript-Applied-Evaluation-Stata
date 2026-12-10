* ----------------------------------------------------------------------------
* Validation script 0574: 44_ch_10__as_printed
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 260 (Chapter 12)
* Variant: the excerpt as printed: the compare panel needs metric and v from
* the elided reshape (text: 'The block below is an excerpt ... reshapes the
* data for the compare panel')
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
net install dashboardbuilder, from("https://raw.githubusercontent.com/ericabooth/dashboardbuilder-stata-public/main/") replace force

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
* -- earlier block 44_ch_09 (44_ch12.tex:226)
sysuse auto, clear
collapse (mean) price mpg weight, by(foreign)

dashboardbuilder init , title("Auto quick look") ///
    subtitle("mean price, mileage, and weight by origin")
dashboardbuilder panel bar , x(foreign) y(price) ///
    title("Domestic cars cost less on average") ///
    ytitle("mean price (USD)")
dashboardbuilder panel table , ///
    title("The numbers behind the chart")
capture mkdir "dashboards"
dashboardbuilder build using ///
    "dashboards/auto_quick.html", replace noopen
di "built: " r(file) " (" r(bytes) " bytes)"

* -- setup for this block
sysuse census, clear
gen double death_rt = 1000 * death    / pop
gen double marr_rt  = 1000 * marriage / pop
gen double div_rt   = 1000 * divorce  / pop
label var pop      "Population"
label var medage   "Median age (years)"
label var death_rt "Deaths per 1,000"
label var marr_rt  "Marriages per 1,000"
label var div_rt   "Divorces per 1,000"

* ==================== The block as printed =========================
* The text says this block stops with r(111).
capture noisily {
* the reference row, then the dashboard registration
preserve
    collapse (rawsum) pop death marriage divorce ///
        (mean) medage [aw=pop]
    gen str28 state = "United States"
    tempfile us
    save "`us'"
restore
append using "`us'"

dashboardbuilder init , title("State explorer") ///
    selector(state) sellabel("Choose a state") ///
    refvalue("United States")
dashboardbuilder tab , name(today) label("Where states stand")
dashboardbuilder tab , name(rank)  label("Rankings")
dashboardbuilder panel kpi , tab(today) ///
    values(pop medage death_rt) title("Headline numbers")
dashboardbuilder panel compare , tab(today) x(metric) y(v) ///
    title("Vital rates vs. the United States")
dashboardbuilder build using ///
    "dashboards/state_explorer.html", replace pdf noopen
}
assert _rc == 111
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 44_ch_10__as_printed"
