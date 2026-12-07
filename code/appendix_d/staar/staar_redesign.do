*==============================================================================*
* staar_redesign.do  --  Appendix D, Example D.2
* How did Grade 4 and Grade 8 STAAR proficiency shift after the 2023 redesign
* (HB 3906), and did the shift differ for reading (ELA) and math?
*
* Data: Texas STAAR results, 2012-2025 (no 2020 administration), school level,
*   from the Education Data Center's State Assessment Data Repository,
*   version 3.1, which republishes the Texas Education Agency's files in one
*   layout. Education Data Center (2026). State Assessment Data Repository
*   (Version 3.1). Retrieved December 5, 2026, from https://www.zelma.ai.
*   The do-file reads staar_slice.zip (1.6 MB), which ships beside it: the
*   176,819 rows and six columns that staar_build_slice.do keeps from the 13
*   yearly files in the full 470 MB download. Set the local rebuild below to
*   1 to download the full files and rebuild the extract instead.
*
* Run from this folder:  do staar_redesign.do
* Outputs: staar_slice.csv (unzipped from the extract), staar_panel.dta (the
*   analysis checkpoint), four trend figures, the estimates in
*   staar_contrasts.dta and staar_estimates.csv, and a log.
*==============================================================================*
version 16
clear all
set more off
set varabbrev off
capture log close staar
log using "staar_redesign.log", name(staar) replace text

*--- 1. Read the extract -------------------------------------------------------*
* rebuild 0 reads the shipped extract; rebuild 1 downloads the full EDC files
* (about 470 MB) and runs the reading loop in staar_build_slice.do first.
local rebuild 0
if `rebuild' do "staar_build_slice.do"
else unzipfile "staar_slice.zip", replace
import delimited using "staar_slice.csv", varnames(1) stringcols(_all) clear
assert _N == 176819

*--- 2. Clean and build the panel ----------------------------------------------*
generate year = 2000 + real(substr(schyear, -2, 2))      // "2018-19" -> 2019
destring proficientorabove_percent, generate(prof) force  // "--" = suppressed
replace prof = 100*prof                                   // share -> percent
label variable prof "Percent proficient or above"
* 2016 was the first year a new vendor (ETS) ran STAAR, and its online system
* lost answers on about 14,220 tests, mostly STAAR A and STAAR L. Flag the year
* so no average mixes it in silently; the estimates below start in 2018 or later.
generate byte flag2016 = year == 2016
label variable flag2016 "2016: online testing failures (new vendor)"
generate byte redesign = year >= 2023
label define redesign 0 "Before 2023" 1 "2023 and after"
label values redesign redesign
* one row per school-grade-subject-year
collapse (mean) prof, by(stateassignedschid schname subject gradelevel year redesign flag2016)
egen long panel_id = group(stateassignedschid gradelevel subject)
egen long school_id = group(stateassignedschid)
label variable panel_id "School-grade-subject panel"
assert !missing(year)
isid panel_id year
count
local nrows = r(N)
assert inrange(`nrows', 150000, 200000)
count if missing(prof)
display as txt "Rows with a suppressed proficiency rate: " as res r(N)
tab year subject
save "staar_panel.dta", replace

*--- 3. Trend figures -----------------------------------------------------------*
foreach sub in ela math {
    local S = cond("`sub'" == "ela", "ELA", "Math")
    preserve
    keep if subject == "`sub'"
    collapse (mean) prof, by(year gradelevel)
    twoway (connected prof year if gradelevel == "G04") ///
           (connected prof year if gradelevel == "G08"), ///
        xline(2022.5, lpattern(dash)) xlabel(2012(2)2024 2025) ///
        ylabel(0(20)100, angle(0)) ///
        legend(order(1 "Grade 4" 2 "Grade 8") rows(1)) ///
        xtitle("Spring of school year") ///
        ytitle("Mean school % proficient or above") ///
        title("`S': mean school proficiency, 2012-2025") ///
        note("Dashed line: 2023 STAAR redesign. No test in 2020; 2016 flagged (online testing failures).")
    graph export "trends_`sub'.png", replace width(2000)
    keep if year >= 2018
    twoway (connected prof year if gradelevel == "G04") ///
           (connected prof year if gradelevel == "G08"), ///
        xline(2022.5, lpattern(dash)) xlabel(2018(1)2025) ///
        ylabel(0(20)100, angle(0)) ///
        legend(order(1 "Grade 4" 2 "Grade 8") rows(1)) ///
        xtitle("Spring of school year") ///
        ytitle("Mean school % proficient or above") ///
        title("`S': mean school proficiency, 2018-2025")
    graph export "trends_`sub'_2018plus.png", replace width(2000)
    restore
}

*--- 4. Pre/post contrasts with panel fixed effects ---------------------------*
* Post = springs 2023-2024; two baselines: 2021-2022, then 2018-2022.
xtset panel_id year
tempname post
postfile `post' str4 subject str9 window double(b se) long(n clusters) ///
    using "staar_contrasts.dta", replace
foreach sub in ela math {
    foreach w in 2021 2018 {
        xtreg prof redesign if subject == "`sub'" & inrange(year, `w', 2024), ///
            fe vce(cluster school_id)
        post `post' ("`sub'") ("`w'-2024") (_b[redesign]) (_se[redesign]) ///
            (e(N)) (e(N_clust))
    }
}
postclose `post'
use "staar_contrasts.dta", clear
format b se %6.2f
list, noobs abbreviate(9)
export delimited using "staar_estimates.csv", replace
log close staar
di "DONE"
