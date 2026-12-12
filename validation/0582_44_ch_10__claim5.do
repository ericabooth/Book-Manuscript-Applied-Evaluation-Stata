* ----------------------------------------------------------------------------
* Validation script 0582: 44_ch_10__claim5
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 260 (Chapter 12)
* Claim: text: the stname ranking stays static (ten rows on the Rankings tab)
* while the other panels filter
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
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace force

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
* DASHBOARD 2 -- the benchmark explorer: selector + reference unit + tabs
* ============================================================================
sysuse census, clear

* rates per 1,000 residents so the compare panel's rows share one scale
gen double death_rt = 1000 * death    / pop
gen double marr_rt  = 1000 * marriage / pop
gen double div_rt   = 1000 * divorce  / pop
label var pop      "Population"
label var medage   "Median age (years)"
label var death_rt "Deaths per 1,000"
label var marr_rt  "Marriages per 1,000"
label var div_rt   "Divorces per 1,000"

* Build the reference row: a synthetic United States aggregate.
* TRIPWIRE -- (rawsum), not (sum). With aweights, collapse rescales every
* (sum) to N x the weighted mean: (sum) pop [aw=pop] returns 467,012,262,
* not the true 1980 total of 225,907,472. (rawsum) leaves the totals
* unweighted, and medage becomes the population-weighted mean of the state
* medians, an approximation to the national median. The asserts below caught this while we built the
* chapter figure.
preserve
    collapse (rawsum) pop death marriage divorce (mean) medage [aw=pop]
    assert pop == 225907472              // 1980 US total in sysuse census
    assert abs(medage   - 30.1) < .05    // weighted mean of state medians
    gen double death_rt = 1000 * death    / pop
    gen double marr_rt  = 1000 * marriage / pop
    gen double div_rt   = 1000 * divorce  / pop
    assert abs(death_rt -  8.7) < .05    // 1980 US crude death rate
    * (tolerance form, not round()==x: rounded doubles rarely compare exactly)
    gen str28 state = "United States"
    tempfile us
    save "`us'"
restore
append using "`us'"
tempfile censusplus
save "`censusplus'"

dashboardbuilder init , title("State explorer") ///
    subtitle("every state against the national picture (1980 census)") ///
    selector(state) sellabel("Choose a state") refvalue("United States")

dashboardbuilder tab , name(today) label("Where states stand")
dashboardbuilder tab , name(rank)  label("Rankings")

* KPI tiles: one row per unit, so the collapse is already done
use "`censusplus'", clear
keep state pop medage death_rt
dashboardbuilder panel kpi , tab(today) values(pop medage death_rt) ///
    title("Headline numbers") ///
    interp("Pick a state above; tiles and bars update. 'United States' is the reference.")

* compare bullet bars: metrics long; the US row draws the | reference markers
use "`censusplus'", clear
keep state death_rt marr_rt div_rt
rename (death_rt marr_rt div_rt) (v1 v2 v3)
reshape long v, i(state) j(metric)
label define metric 1 "Deaths per 1,000" 2 "Marriages per 1,000" 3 "Divorces per 1,000"
label values metric metric
dashboardbuilder panel compare , tab(today) x(metric) y(v) ///
    title("Vital rates vs. the United States") ///
    note("Bar = selected state; | marker = United States. Rates share one scale.") ///
    ytitle("per 1,000 residents")

* a STATIC ranking: rename the selector column so this panel does NOT filter
use "`censusplus'", clear
drop if state == "United States"
gsort -medage
keep in 1/10
rename state stname
dashboardbuilder panel hbar , tab(rank) x(stname) y(medage) ///
    title("Ten oldest states by median age") ytitle("median age (years)")

* full data table on the rankings tab (filterable again)
use "`censusplus'", clear
keep state region pop medage death_rt marr_rt div_rt
dashboardbuilder panel table , tab(rank) title("Every state, every metric")

dashboardbuilder describe        // show the registered plan before building

* -pdf- adds the offline Save-as-PDF button; we skip -truepdf- (CDN at view
* time) so the page stays fully self-contained.
dashboardbuilder build using ///
    "dashboards/state_explorer.html", replace pdf noopen ///
    callout("A teaching example on 1980 census extracts; the point is the layout, not the vintage.") ///
    sourcenote("Source: sysuse census (1980 US census extract shipped with Stata).")

di "built: " r(file) " (" r(bytes) " bytes)"
assert r(bytes) > 30000
capture confirm file "dashboards/state_explorer.html"
assert _rc == 0

* ==================== The block as printed =========================
mata: _s = invtokens(cat("dashboards/state_explorer.html")', " ")
mata: _a = strpos(_s, `"{"id":"p3","type":"hbar","tab":"rank""'); _b = strpos(_s, `"{"id":"p4""')
mata: _g = substr(_s, _a, _b - _a)
mata: st_local("x", strofreal(strpos(_g, `""x":"stname""') > 0))
mata: st_local("sc", strofreal(strpos(_g, `""selcol":"""') > 0))
mata: st_local("nr", strofreal((strlen(_g) - strlen(subinstr(_g, "],[", "", .))) / 3 + 1))
mata: st_local("ns", strofreal((strlen(_s) - strlen(subinstr(_s, `""selcol":"state""', "", .))) / 16))
mata: st_local("sel", strofreal(strpos(_s, `""selector":"state""') > 0))
mata: st_local("eng", strofreal(strpos(_s, "if(!p.selcol || !state.sel) return p.rows;") > 0))
mata: st_local("tb", strofreal((strpos(_s, `"{"id":"p1","type":"kpi","tab":"today""') > 0) + (strpos(_s, `"{"id":"p2","type":"compare","tab":"today""') > 0) + (strpos(_s, `"{"id":"p4","type":"table","tab":"rank""') > 0)))
display "hbar on stname `x', unfiltered `sc', rows `nr'; filtered panels `ns'; selector `sel'; engine `eng'; tabs `tb'"

* ==================== Checks on what the text says =================
assert `x' == 1 & `sc' == 1 & `nr' == 10 & `ns' == 3 & `sel' == 1 & `eng' == 1 & `tb' == 3

display as result "VALIDATION PASSED: 44_ch_10__claim5"
