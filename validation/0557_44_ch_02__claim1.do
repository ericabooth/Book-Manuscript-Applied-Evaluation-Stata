* ----------------------------------------------------------------------------
* Validation script 0557: 44_ch_02__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 43 (Chapter 12)
* Claim: text: to build the report, type webdoc do followed by the filename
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
* -- earlier block 44_ch_02 (44_ch12.tex:43)
clear
set seed 12
set obs 400
gen byte site = 1 + mod(_n - 1, 4)
label define site 1 "Urban North" 2 "Urban South" 3 "Rural East" 4 "Rural West"
label values site site
gen byte completed = runiform() < cond(site <= 2, .7, .5)
label var completed "Completed the program (0/1)"
save "$clean/sites.dta", replace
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

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0557_44_ch_02__claim1.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "skeleton.do", replace
webdoc do skeleton.do

* ==================== Checks on what the text says =================
confirm file report.html
mata: L = cat("report.html")
mata: st_local("h", strofreal(sum(strpos(L, "Q3 Site Outcomes") :> 0)))
mata: st_local("img", strofreal(sum(strpos(L, "<img") :> 0)))
mata: st_local("tab", strofreal(sum(strpos(L, "tabstat completed") :> 0)))
display "`h' `img' `tab'"
assert `h' > 0 & `img' > 0 & `tab' > 0

display as result "VALIDATION PASSED: 44_ch_02__claim1"
