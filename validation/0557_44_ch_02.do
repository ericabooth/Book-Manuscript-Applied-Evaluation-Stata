* ----------------------------------------------------------------------------
* Validation script 0557: 44_ch_02
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 43 (Chapter 12)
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
ssc install webdoc, replace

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
clear
set seed 12
set obs 400
gen byte site = 1 + mod(_n - 1, 4)
label define site 1 "Urban North" 2 "Urban South" 3 "Rural East" 4 "Rural West"
label values site site
gen byte completed = runiform() < cond(site <= 2, .7, .5)
label var completed "Completed the program (0/1)"
save "$clean/sites.dta", replace

* ==================== The block as printed =========================
webdoc init report, replace ///
    header(bstheme)

webdoc put <h1>Q3 Site Outcomes</h1>
webdoc put <p>Enrollment and completion by site,
webdoc put rebuilt from the analytic file.</p>

webdoc stlog
    use "$clean/sites.dta", clear
    tabstat completed, by(site) stat(mean n)
webdoc stlog close

graph bar completed, over(site)
webdoc graph

webdoc put <p>Completion is highest at the two
webdoc put urban sites; see the bar above.</p>

webdoc close

* ==================== Checks on what the text says =================
capture confirm file report.html
assert _rc != 0
assert _N == 400
confirm numeric variable site completed
forvalues u = 1/2 {
    forvalues r = 3/4 {
        quietly summarize completed if site == `u'
        local mu = r(mean)
        quietly summarize completed if site == `r'
        assert `mu' > r(mean)
    }
}

display as result "VALIDATION PASSED: 44_ch_02"
