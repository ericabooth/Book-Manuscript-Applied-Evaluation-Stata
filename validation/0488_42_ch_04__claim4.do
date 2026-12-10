* ----------------------------------------------------------------------------
* Validation script 0488: 42_ch_04__claim4
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 153 (Chapter 10)
* Claim: text: the companion's second map, type(bivariate) on child poverty
* and the uninsured rate, with joint, single-variable, difference, and ratio
* views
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
* -- earlier block 42_ch_04 (42_ch10.tex:153)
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

* ==================== The block as printed =========================
sparkta2 childpov uninsured, id(fips) name(cname) type(bivariate) ///
    search download                                             ///
    title("Child poverty and uninsured rate, Texas counties, CHR 2024 release") ///
    note("Source: County Health Rankings & Roadmaps 2024.")     ///
    width(960) height(620) offline noopen                       ///
    export("`OUT'/02_county_bivariate.html")

* ==================== Checks on what the text says =================
confirm file "`OUT'/02_county_bivariate.html"
mata: st_local("m", strofreal(sum(strpos(cat(st_local("OUT") + "/02_county_bivariate.html"), `""modes":"bivariate|x|y|diff|ratio""') :> 0)))
display "m: `m'"
assert `m' > 0
mata: st_local("x", strofreal(sum(strpos(cat(st_local("OUT") + "/02_county_bivariate.html"), `""xvar":"childpov""') :> 0)))
display "x: `x'"
assert `x' > 0
mata: st_local("y", strofreal(sum(strpos(cat(st_local("OUT") + "/02_county_bivariate.html"), `""yvar":"uninsured""') :> 0)))
display "y: `y'"
assert `y' > 0
mata: st_local("ext", strofreal(sum(strpos(cat(st_local("OUT") + "/02_county_bivariate.html"), `"<script src="http"') :> 0)))
display "ext: `ext'"
assert `ext' == 0


display as result "VALIDATION PASSED: 42_ch_04__claim4"
