* ----------------------------------------------------------------------------
* Validation script 0592: 44_ch_12__claim2
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 422 (Chapter 12)
* Claim: table: the scaffold stamps index.html with version and build date,
* names the folder site-portal-v1.3, and puts the tag in the README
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

* ==================== The block as printed =========================
local stamped "`c(pwd)'/site-portal-$version"
capture mkdir "`stamped'"
capture mkdir "`stamped'/charts"
capture mkdir "`stamped'/data"

* a minimal landing page carrying the visible version-and-date stamp:
tempname idx
file open `idx' using "`stamped'/index.html", write replace
file write `idx' "<!doctype html><html><head>" _n
file write `idx' "<meta charset='utf-8'>" _n
file write `idx' "<title>Site Evaluation Portal</title>" _n
file write `idx' "</head><body>" _n
file write `idx' "<h1>Site Evaluation Portal</h1>" _n
file write `idx' "<p>Version $version, built $S_DATE.</p>" _n
file write `idx' "<ul>" _n
file write `idx' "<li><a href='report.html'>Narrative report</a></li>" _n
file write `idx' "<li><a href='charts/dashboard.html'>Dashboard</a></li>" _n
file write `idx' "</ul>" _n
file write `idx' "</body></html>" _n
file close `idx'

* placeholder pages, so the landing page's two links open before the full
* build (Parts A to E) writes the real report and dashboard:
foreach p in report.html charts/dashboard.html {
    local back = cond(strpos("`p'", "/"), "../index.html", "index.html")
    tempname ph
    file open `ph' using "`stamped'/`p'", write replace
    file write `ph' "<!doctype html><html><head><meta charset='utf-8'>" _n
    file write `ph' "<title>Not built yet</title></head><body>" _n
    file write `ph' "<p>The full build of ch12_portal.do writes this page.</p>" _n
    file write `ph' "<p><a href='`back''>Back to the portal</a></p>" _n
    file write `ph' "</body></html>" _n
    file close `ph'
}

* a README that records the rebuild instruction (the auditor's stamp):
tempname rd
file open `rd' using "`stamped'/README.md", write replace
file write `rd' "# Site Evaluation Portal ($version)" _n _n
file write `rd' "Built $S_DATE from ch12_portal.do." _n _n
file write `rd' "Rebuild: git checkout $version, then run" _n
file write `rd' "ch12_portal.do end to end." _n
file close `rd'

* ==================== Checks on what the text says =================
* Mata reads $S_DATE through a local (st_global() does not return it on Stata 16)
local _sd "$S_DATE"
confirm file "site-portal-v1.3/index.html"
confirm file "site-portal-v1.3/README.md"
mata: st_local("v", strofreal(sum(cat("site-portal-v1.3/index.html") :== ("<p>Version v1.3, built " + st_local("_sd") + ".</p>"))))
mata: _R = cat("site-portal-v1.3/README.md")
mata: st_local("b", strofreal(sum(_R :== ("Built " + st_local("_sd") + " from ch12_portal.do."))))
mata: st_local("g", strofreal(sum(_R :== "Rebuild: git checkout v1.3, then run")))
display "index stamp `v', README date `b', README tag `g'"
assert `v' == 1 & `b' == 1 & `g' == 1
assert "$S_DATE" == c(current_date)

display as result "VALIDATION PASSED: 44_ch_12__claim2"
