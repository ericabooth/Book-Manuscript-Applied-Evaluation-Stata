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
* reghdfe needs ftools and require, so those come first; csdid is used by
* ch08_did.do (drdid is kept for readers on csdid 1.x).
version 16                     // written for Stata 16 or newer
foreach pkg in estout coefplot gtools ftools require reghdfe usepackage ///
    oaxaca drdid csdid {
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
* The rest of the authors' SSC packages the chapters teach:
*   googlesheets (Ch 11; also needs the OAuth setup in Appendix A),
*   statashiny and dashboardbuilder (Ch 12), convertanything and importr (Ch 4;
*   importr needs R with haven or Python with pyreadr to run), surveymap (Ch 5),
*   editanything and writeinput (Ch 15).
foreach pkg in googlesheets statashiny dashboardbuilder convertanything ///
    importr surveymap editanything writeinput {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}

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

* webdoc2 (Chapter 12) needs Ben Jann's webdoc first; net get copies its
* editable Bootstrap header.html into the current folder (optional to edit).
capture which webdoc
if _rc ssc install webdoc, replace
capture which webdoc2
if _rc net install webdoc2, from("`gh'/webdoc2-stata-public/main/") replace force
* mergemap (Chapter 6):
capture which mergemap
if _rc net install mergemap, from("`gh'/mergemap-stata-public/main/") replace force
* sparkta2 (Chapter 10) needs Stata 17 or later; its first map call downloads
* its JavaScript and boundary files into PLUS.
if c(stata_version) >= 17 {
    capture which sparkta2
    if _rc net install sparkta2, from("`gh'/sparkta2-stata-public/main/") replace force
}

di as result "Package setup complete."
