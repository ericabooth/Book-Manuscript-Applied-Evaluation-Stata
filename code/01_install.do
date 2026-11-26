*==============================================================================*
* 01_install.do  --  One-time package setup
* Applied Program Evaluation Using Stata  (Booth & Teas)
*
* Installs the community-contributed packages the book relies on. Run once per machine.
* Everything here is free; -capture- lets the file rerun without error if a
* package is already installed.
*==============================================================================*

*--- Community packages from SSC ----------------------------------------------*
* usepackage (Booth, SSC) is itself a package-loader: -usepackage- installs
* and loads a named list of packages in one call, which teams use to pin a
* project's toolchain. Installed here the ordinary way; see help usepackage.
* csdid needs drdid; both are used by ch08_did.do.
foreach pkg in estout coefplot gtools ftools reghdfe usepackage oaxaca ///
    drdid csdid {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}

*--- Public-data access packages ----------------------------------------------*
* getcensus     : American Community Survey pulls (needs a free Census API key)
*                 and the jsonio package
* educationdata : Urban Institute Education Data Portal (no key); needs libjson
capture which jsonio
if _rc ssc install jsonio, replace             // getcensus dependency
capture which getcensus
if _rc ssc install getcensus, replace
capture which educationdata
if _rc ssc install educationdata, replace
capture findfile libjson.mlib                  // libjson is a Mata library, not an ado
if _rc ssc install libjson, replace            // educationdata dependency

*--- The book's own packages on SSC -------------------------------------------*
* Twenty of the authors' packages are on SSC (Appendix C lists them all).
* These are the ones the companion do-files call:
*   webapi        ch03_webapi.do (and the guarded ch12 portal build)
*   googlechart   ch10_googlechart.do, ch12_portal.do
*   statplot      ch09_graphs.do (with N. J. Cox)
*   nearmrg       ch06_longitudinal.do
*   srctag        ch05_datadictionary.do (installs srcfind too)
*   projectbuilder, combineall, datadictionary, reshapehelper (built for the book)
foreach pkg in webapi googlechart statplot nearmrg srctag ///
    projectbuilder combineall datadictionary reshapehelper {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}
* Uncomment the ones you want:
* ssc install googlesheets, replace       // also needs the OAuth setup (Appendix A)
* ssc install statashiny, replace
* ssc install dashboardbuilder, replace  // needs Python 3 (stdlib only); required by ch12_dashboardbuilder.do
* ssc install convertanything, replace
* ssc install importr, replace  // needs R (haven) or python pyreadstat to run
* ssc install surveymap, replace
* ssc install writeinput, replace
* ssc install editanything, replace

*--- The book's own packages on GitHub ----------------------------------------*
* Ten of the packages built for this book, plus peerpick (Chapter 8 and the
* capstone) and datadeposit (ch15_deposit.do), install from the authors' GitHub
* with one net line each.
local gh "https://raw.githubusercontent.com/ericabooth"
foreach pkg in cxchangelog rateshrink conformalpred hlmr2 peermatch roisim ///
    suppress riskscan undummy synthgen peerpick {
    capture which `pkg'
    if _rc net install `pkg', from("`gh'/`pkg'-stata-public/main/") replace force
}
* datadeposit's repository also holds its R and Python packages, so its name
* has no -stata-public suffix. R is optional (it writes the .rds copy).
capture which datadeposit
if _rc net install datadeposit, from("`gh'/datadeposit/main/") replace force

* Optional GitHub packages. Uncomment the ones you want:
* webdoc2 needs Ben Jann's webdoc first, and a separate net get for its
* Bootstrap header.html (net get drops ancillary files in the current dir):
* ssc install webdoc, replace
* net install webdoc2, from("`gh'/webdoc2-stata-public/main/") replace force
* net get webdoc2, from("`gh'/webdoc2-stata-public/main/")
* sparkta2 (Stata 17+); the first map call downloads its JavaScript and boundary
* files into PLUS; required by ch10_sparkta2.do:
* net install sparkta2, from("`gh'/sparkta2-stata-public/main/") replace force
* mergemap (Chapter 6):
* net install mergemap, from("`gh'/mergemap-stata-public/main/") replace force

di as result "Package setup complete."
