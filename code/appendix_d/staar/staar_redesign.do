*==============================================================================*
* staar_redesign.do  --  Appendix D, Example D.2
* How did Grade 4 and Grade 8 STAAR proficiency shift after the 2023 redesign
* (HB 3906), and did the shift differ for reading (ELA) and math?
*
* Data: Texas STAAR results, 2012-2025 (no 2020 administration), school level,
*   from the Education Data Center's State Assessment Data Repository,
*   version 3.1 (zelma.ai/data), which republishes the Texas Education Agency's
*   files in one layout. One public zip (about 470 MB; about 7 GB unzipped, of which the 13 yearly files used here are 5.3 GB):
*   https://storage.googleapis.com/edc-education-exports/3.1/edc-3.1-texas.zip
*   No key or account. The do-file downloads and unzips it on the first run.
*
* Run from this folder:  do staar_redesign.do
* Outputs: staar_panel.dta (the analysis checkpoint), four trend figures,
*   staar_estimates.csv, and a log.
* Memory: each yearly CSV is read one at a time, only the needed columns,
*   and filtered before the next one loads; under 4 GB of RAM is enough.
*==============================================================================*
version 16
clear all
set more off
set varabbrev off
capture log close staar
log using "staar_redesign.log", name(staar) replace text

*--- 1. Get the files (first run only) ----------------------------------------*
local zip "edc-3.1-texas.zip"
local url "https://storage.googleapis.com/edc-education-exports/3.1/`zip'"
capture confirm file "edc-3.1-texas-2025.csv"
if _rc {
    capture confirm file "`zip'"
    if _rc copy "`url'" "`zip'"
    unzipfile "`zip'", replace
}

*--- 2. Read each year, keep only the slice the question needs ----------------*
* One file per spring; 2020 has none (no STAAR administration that year).
* Columns 4-34 hold the year, level, school, test, subject, grade, group,
* and proficiency fields; reading only those keeps each import small.
tempfile master
clear
save `master', emptyok
local years 2012 2013 2014 2015 2016 2017 2018 2019 2021 2022 2023 2024 2025
foreach y of local years {
    import delimited using "edc-3.1-texas-`y'.csv", varnames(1) ///
        colrange(4:34) stringcols(_all) case(lower) clear
    keep if datalevel == "School"
    keep if inlist(gradelevel, "G04", "G08")
    keep if studentsubgroup == "All Students"
    keep if assmtname == "STAAR - English"
    keep if inlist(subject, "ela", "math")
    keep schyear stateassignedschid schname subject gradelevel ///
        proficientorabove_percent
    append using `master'
    save `master', replace
}

*--- 3. Clean and build the panel ----------------------------------------------*
generate year = 2000 + real(substr(schyear, -2, 2))      // "2018-19" -> 2019
destring proficientorabove_percent, generate(prof) force  // "--" = suppressed
replace prof = 100*prof                                   // share -> percent
label variable prof "Percent proficient or above"
* 2016 was the first year a new vendor (ETS) ran STAAR, and its online system
* lost answers on about 14,000 tests, mostly STAAR A and STAAR L. Flag the year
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

*--- 4. Trend figures -----------------------------------------------------------*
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

*--- 5. Pre/post contrasts with panel fixed effects ---------------------------*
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
