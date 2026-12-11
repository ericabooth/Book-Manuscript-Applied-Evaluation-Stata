* ----------------------------------------------------------------------------
* Validation script 0590: 44_ch_14
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 522 (Chapter 12)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text (Chapter 10): 'googlechart needs Stata~17 or later' and, for sparkta2, 'You need Stata~17 or newer'"
    exit
}

* Packages this block uses, installed into the empty folder above
ssc install googlechart, replace
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force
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
local yr   2024
local site "https://www.countyhealthrankings.org"
local path "sites/default/files/media/document"
capture confirm file "$raw/chr`yr'.csv"
if _rc {
    capture confirm file "`shipped'/chr`yr'.csv"
    if !_rc copy "`shipped'/chr`yr'.csv" "$raw/chr`yr'.csv"
    else copy "`site'/`path'/analytic_data`yr'.csv" ///
         "$raw/chr`yr'.csv", replace
}
di "DOWNLOAD_OK"

*--- 2. Import and inspect the damage ------------------------------------------*
import delimited "$raw/chr`yr'.csv", clear varnames(1)
di "IMPORT_OK  vars = " c(k) "  obs = " _N

* The file's first data row is a second, machine-readable label row, so every
* column imports as a string. Look at it, then drop it.
list statefipscode countyfipscode name in 1/3, clean noobs

* BEFORE: the names Stata munged from the long header phrases
describe prematuredeathrawvalue childreninpovertyrawvalue

drop in 1            // the label row
di "LABELROW_DROPPED  obs = " _N

*--- 3. Rename the munged names, keep what we need -----------------------------*
rename prematuredeathrawvalue    yrslost
rename childreninpovertyrawvalue childpov
rename uninsuredrawvalue         uninsured
rename digitfipscode             fips
rename stateabbreviation         state
keep fips state name yrslost childpov uninsured
destring yrslost childpov uninsured, replace

* AFTER: short names, numeric storage, original labels intact
describe yrslost childpov uninsured

*--- 4. Keep Texas: grab the state row's official values, then counties only ---*
* The CHR file also has national and state rows (county FIPS "000"); use the Texas
* state row for the figure's reference lines instead of recomputing a mean.
summarize yrslost if state=="TX" & name=="Texas"
local tx_yrslost = r(mean)
summarize childpov if state=="TX" & name=="Texas"
local tx_childpov = 100*r(mean)
summarize uninsured if state=="TX" & name=="Texas"
local tx_uninsured = 100*r(mean)

keep if state=="TX" & name!="Texas"
di "TX_COUNTIES  obs = " _N
assert _N==254

* Child poverty and uninsured arrive as proportions; report in percent.
replace childpov  = 100*childpov
replace uninsured = 100*uninsured
di "TX statewide: yrslost = " %6.0fc `tx_yrslost' ///
   "  childpov = " %4.1f `tx_childpov' ///
   "  uninsured = " %4.1f `tx_uninsured'

* CHR suppresses estimates too unstable to publish; count what we lost.
count if missing(yrslost)
di "MISSING_YRSLOST = " r(N)

*--- 5. A simple need index and the five highest-need counties ------------------*
egen zd = std(yrslost)
egen zp = std(childpov)
gen need = (zd + zp)/2
label var need "mean of z(yrslost) and z(childpov)"

gen cname = subinstr(name, " County", "", 1)
gsort -need
format yrslost %8.0fc
format childpov uninsured %4.1f
list cname yrslost childpov uninsured in 1/5, clean noobs

save "$clean/chr`yr'_tx.dta", replace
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
clear
set seed 12
set obs 400
gen byte site = 1 + mod(_n - 1, 4)
label define site 1 "Urban North" 2 "Urban South" 3 "Rural East" 4 "Rural West"
label values site site
gen byte completed = runiform() < cond(site <= 2, .7, .5)
label var completed "Completed the program (0/1)"
save "$clean/sites.dta", replace
capture mkdir "`c(pwd)'/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "`c(pwd)'/data/chr_states_2025.csv", replace

* ==================== The block as printed =========================
* 2a. CHART online: googlechart interactive page
import delimited using ///
    "`c(pwd)'/data/chr_states_2025.csv", varnames(1) clear
googlechart uninsured, name(geo_code) type(geo) ///
    georegion("US") georesolution("us-states") ///
    scheme(blues) download datatable ///
    title("Uninsured rate by state, CHR 2025 release") ///
    noopen export("$charts/geo_uninsured.html")

* 2b. CHART offline: sparkta2 county map
use "$VALDIR/clean/chr2024_tx.dta", clear
destring fips, replace
gen county = cname
gen completed = uninsured
* (load your county file first: fips, county, completed)
sparkta2 completed, id(fips) name(county) ///
    type(choropleth) scheme(blues) ///
    offline noopen ///
    export("$charts/county_map.html")

* ==================== Checks on what the text says =================
* audit 2026-12-09: the googlechart page loads Google's library, and the
* sparkta2 map loads no script from a server
mata: st_local("_gs", strofreal(sum(strpos(cat(st_global("charts") + "/geo_uninsured.html"), "gstatic.com") :> 0)))
display "_gs: `_gs'"
assert `_gs' > 0
mata: st_local("_ex", strofreal(sum(strpos(cat(st_global("charts") + "/county_map.html"), `"<script src="http"') :> 0)))
display "_ex: `_ex'"
assert `_ex' == 0
mata: st_local("_d3", strofreal(sum(strpos(cat(st_global("charts") + "/county_map.html"), "d3") :> 0)))
display "_d3: `_d3'"
assert `_d3' > 0

confirm file "$charts/geo_uninsured.html"
confirm file "$charts/county_map.html"

display as result "VALIDATION PASSED: 44_ch_14"
