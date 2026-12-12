* ----------------------------------------------------------------------------
* Validation script 0596: 44_ch_16__claim2
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 559 (Chapter 12)
* Claim: text: the portal index carries the version and the build date from
* $S_DATE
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
ssc install webdoc, replace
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
* -- earlier block 44_ch_16 (44_ch12.tex:559)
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
* 4. WRAP: webdoc2 assembles the one page
wdinit "$portal/index", replace
wputh1 Q3 Site Outcomes
wput   Rebuilt from the analysis on $S_DATE.
wputh2 Interactive dashboard
wdiframe "charts/dashboard.html", height(640)
wputh2 Uninsured by state
wdiframe "charts/geo_uninsured.html", height(600)
wputh2 Completion by county (offline map)
wdiframe "charts/county_map.html", height(680)
webdoc put <hr>
wput Version $version, built $S_DATE.
webdoc close

* the earlier blocks, saved as do-files the way the text describes
capture mkdir "$VALDIR/blk"
copy "$VALDIR/0596_44_ch_16__claim2.blk00.txt" "$VALDIR/blk/00.do", replace

* ==================== The block as printed =========================
copy "blk/00.do" "portal_index.do", replace
webdoc2 portal_index.do

* ==================== Checks on what the text says =================
local _sd "$S_DATE"
confirm file "$portal/index.html"
mata: _s = invtokens(cat(st_global("portal") + "/index.html")', char(10))
mata: st_local("v", strofreal(strpos(_s, "Version v1.3, built " + st_local("_sd") + ".") > 0))
mata: st_local("r", strofreal(strpos(_s, "Rebuilt from the analysis on " + st_local("_sd") + ".") > 0))
display "dated stamp `v', dated rebuild line `r'"
assert `v' == 1 & `r' == 1

display as result "VALIDATION PASSED: 44_ch_16__claim2"
