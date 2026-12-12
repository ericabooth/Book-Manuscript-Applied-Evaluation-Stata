* ----------------------------------------------------------------------------
* Validation script 0583: 44_ch_10__claim6
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 260 (Chapter 12)
* Claim: text: the DASHBOARD 2a block runs the printed excerpt line for line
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

* ==================== The block as printed =========================
* DASHBOARD 2a -- the chapter's excerpt, line for line, with the steps the
* text tells you to add: the rate lines after sysuse census, the same three
* rate lines for the United States row after its collapse, and the keep,
* rename, reshape, and label lines before the compare panel. It writes the
* same file that the full build below then rebuilds with its extra panels,
* subtitle, notes, callout, and source line.
* ============================================================================
sysuse census, clear
gen double death_rt = 1000 * death    / pop
gen double marr_rt  = 1000 * marriage / pop
gen double div_rt   = 1000 * divorce  / pop
label var pop      "Population"
label var medage   "Median age (years)"
label var death_rt "Deaths per 1,000"
label var marr_rt  "Marriages per 1,000"
label var div_rt   "Divorces per 1,000"

* the reference row, then the dashboard registration
preserve
    collapse (rawsum) pop death marriage divorce ///
        (mean) medage [aw=pop]
    gen double death_rt = 1000 * death    / pop
    gen double marr_rt  = 1000 * marriage / pop
    gen double div_rt   = 1000 * divorce  / pop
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
keep state death_rt marr_rt div_rt
rename (death_rt marr_rt div_rt) (v1 v2 v3)
reshape long v, i(state) j(metric)
label define metric 1 "Deaths per 1,000" 2 "Marriages per 1,000" 3 "Divorces per 1,000"
label values metric metric
dashboardbuilder panel compare , tab(today) x(metric) y(v) ///
    title("Vital rates vs. the United States")
dashboardbuilder build using ///
    "dashboards/state_explorer.html", replace pdf noopen
di "built: " r(file) " (" r(bytes) " bytes)"
assert r(npanels) == 2
assert abs(v - 8.7) < .05 if state == "United States" & metric == 1

* ==================== Checks on what the text says =================
confirm file dashboards/state_explorer.html
mata:
T = cat(st_global("BOOKROOT") + "/LaTeXBookCode/src/chapters/44_ch12.tex")
i0 = select(1::rows(T), strpos(T, "The block marked \texttt{DASHBOARD 2a}") :> 0)[1]
b0 = select(1::rows(T), (T :== "\begin{verbatim}") :& ((1::rows(T)) :> i0))[1]
e0 = select(1::rows(T), (T :== "\end{verbatim}") :& ((1::rows(T)) :> b0))[1]
P = strtrim(T[|b0 + 1 \ e0 - 1|])
P = select(P, P :!= "")
D = cat(st_global("BOOKROOT") + "/code/ch12_dashboardbuilder.do")
d0 = select(1::rows(D), strpos(D, "DASHBOARD 2a") :> 0)[1]
d1 = select(1::rows(D), (strpos(D, "DASHBOARD 2 --") :> 0) :& ((1::rows(D)) :> d0))[1]
Q = strtrim(D[|d0 \ d1|])
j = 1
miss = 0
for (k = 1; k <= rows(P); k++) {
    hit = 0
    while (j <= rows(Q)) {
        if (Q[j] == P[k]) {
            hit = 1
            break
        }
        j++
    }
    if (hit) j++
    else {
        printf("not in DASHBOARD 2a, in order: %s\n", P[k])
        miss = miss + 1
        j = 1
    }
}
printf("printed lines %f, missing %f\n", rows(P), miss)
st_local("pl", strofreal(rows(P)))
st_local("miss", strofreal(miss))
end
assert `pl' >= 15 & `miss' == 0

display as result "VALIDATION PASSED: 44_ch_10__claim6"
