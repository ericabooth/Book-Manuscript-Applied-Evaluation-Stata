* ----------------------------------------------------------------------------
* Validation script 0242: 23_ch_24__claim2
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 612 (Chapter 5)
* Claim: text: the demo waves come from the package's test file and
* ch05_demo_inputs.do writes them (same data)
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
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace force
ssc install datadictionary, replace
ssc install srctag, replace
ssc install surveymap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* -- setup for this block
do "$BOOKROOT/code/ch05_demo_inputs.do"
capture mkdir tb
set seed 20260714
global ddtmp "tb"
* ---- wave 1 (2019) ----
clear
set obs 180
gen int id = _n
gen byte q1 = runiformint(1, 5)
label variable q1 "Overall job satisfaction (1-5)"
label define agree4 1 "Strongly disagree" 2 "Disagree" 3 "Agree" 4 "Strongly agree"
gen byte q2 = runiformint(1, 4)
label values q2 agree4
label variable q2 "I feel supported by my supervisor"
label define yesno 0 "No" 1 "Yes"
gen byte q3 = runiformint(0, 1)
label values q3 yesno
label variable q3 "Considered leaving job in past year"
gen byte q4 = runiformint(1, 4)
label values q4 agree4
label variable q4 "My workload is manageable"
gen byte q5 = runiformint(1, 10)
label variable q5 "Self-rated wellbeing (1-10)"
gen byte _oc = runiformint(1, 6)
gen str9 occupation = cond(_oc == 1, "Teacher",              ///
    cond(_oc == 2, "teacher", cond(_oc == 3, "Nurse",        ///
    cond(_oc == 4, "nurse", cond(_oc == 5, "Admin", "Counselor")))))
drop _oc
label variable occupation "Occupation (free text)"
gen hours = round(rnormal(42, 6), .5)
replace hours = . if runiform() < .08
format hours %5.1f
label variable hours "Weekly work hours (self-report)"
note q2: Core supervisor-support item; fielded every wave.
note hours: Self-reported average weekly hours.
char q2[srctag] "staff_survey_w1.dta"
char hours[srctag] "staff_survey_w1.dta"
char q2[module] "core"
label data "Staff wellbeing survey, wave 1 (2019)"
save "$ddtmp/staff_survey_w1.dta", replace

* ---- wave 2 (2021): q4 dropped, q6 added, pandemic missingness in hours ----
clear
set obs 210
gen int id = _n
gen byte q1 = runiformint(1, 5)
label variable q1 "Overall job satisfaction (1-5)"
label define agree4 1 "Strongly disagree" 2 "Disagree" 3 "Agree" 4 "Strongly agree"
gen byte q2 = runiformint(1, 4)
label values q2 agree4
label variable q2 "I feel supported by my supervisor"
label define yesno 0 "No" 1 "Yes"
gen byte q3 = runiformint(0, 1)
label values q3 yesno
label variable q3 "Considered leaving job in past year"
gen byte q5 = runiformint(1, 10)
label variable q5 "Self-rated wellbeing (1-10)"
gen byte q6 = runiformint(1, 4)
label values q6 agree4
label variable q6 "I feel burned out at work"
gen byte _oc = runiformint(1, 6)
gen str9 occupation = cond(_oc == 1, "Teacher",              ///
    cond(_oc == 2, "teacher", cond(_oc == 3, "Nurse",        ///
    cond(_oc == 4, "nurse", cond(_oc == 5, "Admin", "Counselor")))))
drop _oc
label variable occupation "Occupation (free text)"
gen hours = round(rnormal(41, 7), .5)
replace hours = . if runiform() < .15
format hours %5.1f
label variable hours "Weekly work hours (self-report)"
note q2: Core supervisor-support item; fielded every wave.
note hours: Self-reported average weekly hours.
char q2[srctag] "staff_survey_w2.dta"
char hours[srctag] "staff_survey_w2.dta"
char q2[module] "core"
label data "Staff wellbeing survey, wave 2 (2021)"
save "$ddtmp/staff_survey_w2.dta", replace

* ---- wave 3 (2023): q2 recoded to 5-pt agree5, q7 added, q1 reworded ----
clear
set obs 195
gen int id = _n
gen byte q1 = runiformint(1, 5)
label variable q1 "Overall satisfaction with job (1-5 scale)"
label define agree5 1 "Strongly disagree" 2 "Somewhat disagree" ///
    3 "Neither agree nor disagree" 4 "Somewhat agree" 5 "Strongly agree"
gen byte q2 = runiformint(1, 5)
label values q2 agree5
label variable q2 "I feel supported by my supervisor"
label define yesno 0 "No" 1 "Yes"
gen byte q3 = runiformint(0, 1)
label values q3 yesno
label variable q3 "Considered leaving job in past year"
gen byte q5 = runiformint(1, 10)
label variable q5 "Self-rated wellbeing (1-10)"
label define agree4 1 "Strongly disagree" 2 "Disagree" 3 "Agree" 4 "Strongly agree"
gen byte q6 = runiformint(1, 4)
label values q6 agree4
label variable q6 "I feel burned out at work"
gen byte q7 = runiformint(0, 1)
label values q7 yesno
label variable q7 "Would recommend this workplace to others"
gen byte _oc = runiformint(1, 6)
gen str9 occupation = cond(_oc == 1, "Teacher",              ///
    cond(_oc == 2, "teacher", cond(_oc == 3, "Nurse",        ///
    cond(_oc == 4, "nurse", cond(_oc == 5, "Admin", "Counselor")))))
drop _oc
label variable occupation "Occupation (free text)"
gen hours = round(rnormal(42, 6), .5)
replace hours = . if runiform() < .10
format hours %5.1f
label variable hours "Weekly work hours (self-report)"
note q2: Recoded from 4-point (agree4) to 5-point (agree5) in 2023.
note hours: Self-reported average weekly hours.
char q2[srctag] "staff_survey_w3.dta"
char hours[srctag] "staff_survey_w3.dta"
char q2[module] "core"
label data "Staff wellbeing survey, wave 3 (2023)"
save "$ddtmp/staff_survey_w3.dta", replace

* ==================== The block as printed =========================
forvalues i = 1/3 {
    use staff_survey_w`i'.dta, clear
    cf _all using tb/staff_survey_w`i'.dta, all
}

display as result "VALIDATION PASSED: 23_ch_24__claim2"
