* ----------------------------------------------------------------------------
* Validation script 0480: 42_ch_04
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 153 (Chapter 10)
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
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata~17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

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

* ==================== The block as printed =========================
local OUT "`c(pwd)'/sparkta2_charts"
capture mkdir "`OUT'"
use "$clean/chr2024_tx.dta", clear
destring fips, replace
isid fips
label variable uninsured "Uninsured (%)"
label variable childpov  "Children in poverty (%)"
label variable yrslost   "Premature death (YPLL per 100,000)"
sparkta2 uninsured, id(fips) name(cname)        ///
    type(choropleth) classes(jenks) scheme(blues) ///
    tooltipvars(childpov yrslost)                 ///
    search download datatable                     ///
    title("Uninsured rate by county, CHR 2024 release") ///
    note("Source: County Health Rankings & Roadmaps 2024.") ///
    width(960) height(620) offline noopen         ///
    export("`OUT'/01_county_uninsured.html")

* ==================== Checks on what the text says =================
preserve
capture noisily {
* audit 2026-12-09: the first call cached the drawing code and boundaries in PLUS
local _c "`c(sysdir_plus)'s/sparkta2/"
foreach f in d3.min.js sparkta2_engine.js topojson-client.min.js texas_counties.topojson {
    confirm file "`_c'`f'"
}
mata: _s = invtokens(cat(st_local("_c") + "texas_counties.topojson")', "")
* county ids are "id":"48" plus three digits; the state's own id is "id":"48"
mata: _a = `""id":"48"'; _b = `""id":"48""'
mata: st_local("_nc", strofreal((strlen(_s) - strlen(subinstr(_s, _a, "", .))) / 8 - (strlen(_s) - strlen(subinstr(_s, _b, "", .))) / 9))
display "Texas county ids in the boundary file: `_nc'"
assert `_nc' == 254
* the page config the text describes
mata: _L = cat(st_local("OUT") + "/01_county_uninsured.html")
foreach k in `""search":1"' `""download":1"' `""datatable":1"' `""classes":"jenks""' `""scheme":"blues""' {
    mata: st_local("_h", strofreal(sum(strpos(_L, `"`k'"') :> 0)))
    display `"`k': `_h'"'
    assert `_h' > 0
}
* later calls reuse the cache: mark the cached D3, rebuild, and find the mark
tempname _m
file open `_m' using "`_c'd3.min.js", write append text
file write `_m' _n "/* zz-audit cache mark */" _n
file close `_m'
log using zz_reuse.log, text replace name(zzr)
sparkta2 uninsured, id(fips) name(cname) type(choropleth) offline noopen export("`OUT'/zz_reuse.html")
log close zzr
mata: st_local("_mk", strofreal(sum(strpos(cat(st_local("OUT") + "/zz_reuse.html"), "zz-audit cache mark") :> 0)))
mata: st_local("_fe", strofreal(sum(strpos(cat("zz_reuse.log"), "sparkta2: fetching") :> 0)))
display "cache mark in the new page: `_mk'; fetches on the second call: `_fe'"
assert `_mk' > 0 & `_fe' == 0
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
confirm file "`OUT'/01_county_uninsured.html"
assert _N == 254
quietly summarize uninsured, detail
display r(min) " " r(p50) " " r(max)
assert abs(r(min) - 5) < 0.5 & abs(r(max) - 46) < 0.5 & abs(r(p50) - 22) < 0.5
assert uninsured == r(max) if fips == 48261
assert uninsured == r(min) if fips == 48301
list cname uninsured if inlist(fips, 48085, 48121, 48261, 48301), noobs
assert abs(uninsured - 11) < 0.5 if fips == 48085
assert abs(uninsured - 12) < 0.5 if fips == 48121
mata: L = cat(st_local("OUT") + "/01_county_uninsured.html")
mata: st_local("ext", strofreal(sum(strpos(L, `"<script src="http"') :> 0)))
display "external script tags: `ext'"
assert `ext' == 0
mata: st_local("leg", strofreal(sum(strpos(L, `""xlabel":"Uninsured (%)""') :> 0)))
mata: st_local("tt", strofreal(sum(strpos(L, `""label":"Children in poverty (%)""') :> 0)))
mata: st_local("tt2", strofreal(sum(strpos(L, `""label":"Premature death (YPLL per 100,000)""') :> 0)))
display "premature-death hover row `tt2'"
assert `tt2' > 0
mata: st_local("src", strofreal(sum(strpos(L, "Source: County Health Rankings") :> 0)))
display "legend `leg' tooltip `tt' note `src'"
assert `leg' > 0 & `tt' > 0 & `src' > 0

display as result "VALIDATION PASSED: 42_ch_04"
