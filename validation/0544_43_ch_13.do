* ----------------------------------------------------------------------------
* Validation script 0544: 43_ch_13
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 308 (Chapter 11)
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
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: googlesheets needs Stata 17 or later"
    exit
}

* Packages this block uses, installed into the empty folder above
net install googlesheets, from("https://raw.githubusercontent.com/ericabooth/googlesheets-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
global output "$VALDIR/output"
capture mkdir "$output"
* -- earlier block 43_ch_04 (43_ch11.tex:157)
local gh "https://raw.githubusercontent.com/ericabooth"
net install googlesheets, ///
    from("`gh'/googlesheets-stata-public/main/") replace force
* -- earlier block 43_ch_05 (43_ch11.tex:196)
* The Google sign-in and a scratch spreadsheet, from the environment
local gsclient : env GS_CLIENT
local gstoken : env GS_TOKEN
local gssheet : env GS_SHEET
if `"`gsclient'"' == "" | `"`gstoken'"' == "" | `"`gssheet'"' == "" {
    display "VALIDATION SKIPPED: set GS_CLIENT (the OAuth client file), GS_TOKEN (its token file), and GS_SHEET (the ID of a scratch spreadsheet) to run the Google Sheets blocks"
    exit
}
* work on copies, so a token refresh never rewrites the originals
capture mkdir "$VALDIR/gs"
copy `"`gsclient'"' "$VALDIR/gs/client.json", replace
copy `"`gstoken'"' "$VALDIR/gs/token.json", replace
global GS_CLIENT "$VALDIR/gs/client.json"
global GS_TOKEN "$VALDIR/gs/token.json"
global SS "`gssheet'"
* the County Health Rankings file the first block reads from data/
capture mkdir "$VALDIR/data"
copy "$BOOKROOT/code/data/chr_states_2025.csv" "$VALDIR/data/chr_states_2025.csv", replace
* no Sheet yet? create one and point $SS at its ID:
*   googlesheets create, title("Stata Ch11 Test")
*   global SS "`r(id)'"
import delimited using ///
    "`c(pwd)'/data/chr_states_2025.csv", varnames(1) clear
googlesheets ping, spreadsheet("$SS")
* -- earlier block 43_ch_06 (43_ch11.tex:208)
capture googlesheets deletesheet, spreadsheet("$SS") ///
    title("CHR states 2025")
googlesheets addsheet, spreadsheet("$SS") ///
    title("CHR states 2025")
* -- earlier block 43_ch_07 (43_ch11.tex:218)
googlesheets export using "$SS", ///
    sheet("CHR states 2025") firstrow(variables)
* -- earlier block 43_ch_08 (43_ch11.tex:229)
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("A1:K1") ///
    bgcolor("#1F3864") fgcolor("#FFFFFF") bold ///
    font("Arial") fontsize(12)
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("E2:E52") ///
    numfmt(`""$"#,##0"')
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("H2:H52") numfmt("0.0")
* -- earlier block 43_ch_09 (43_ch11.tex:247)
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(M1) string("2025 County Health Rankings")
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(M2) string("Built in Stata on `=c(current_date)'")
* -- earlier block 43_ch_10 (43_ch11.tex:257)
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(M3) string("Mean uninsured (%)")
quietly summarize uninsured
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(N3) value(`=round(r(mean),.1)')
* -- earlier block 43_ch_11 (43_ch11.tex:268)
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(M4) string("Max uninsured (%)")
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(N4) formula("=MAX(H2:H52)")
* -- earlier block 43_ch_12 (43_ch11.tex:278)
correlate uninsured median_income ///
    premature_death child_poverty
matrix C = r(C)
googlesheets put using "$SS", sheet("CHR states 2025") ///
    cell(M6) matrix(C)

* ==================== The block as printed =========================
preserve
    gsort -uninsured
    keep in 1/15
    keep state uninsured
    capture googlesheets deletesheet, spreadsheet("$SS") ///
        title("Top15 uninsured")
    googlesheets addsheet, spreadsheet("$SS") ///
        title("Top15 uninsured")
    googlesheets export using "$SS", ///
        sheet("Top15 uninsured") firstrow(variables)
restore

googlesheets addchart using "$SS", ///
    sheet("Top15 uninsured") type(bar) ///
    domain(A2:A16) series(B2:B16) ///
    names("Uninsured (%)") ///
    title("States with the highest uninsured rate") ///
    xlabel("Uninsured (%)") legendpos(NONE) ///
    targetsheet("Top15 uninsured") anchor(D2) ///
    width(620) height(420)

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* addchart stores nothing itself, r(value) is the chartId Google assigned (internal _gs_field call)
local cid13 `"`r(value)'"'
assert `"`cid13'"' != ""
confirm integer number `cid13'
* the restore in the block brought back the full extract
assert _N == 51 & c(k) == 11
* rebuild the top-fifteen block the way the block does
gsort -uninsured
* the 15th-highest rate is above the 16th, so the fifteen highest states are one fixed set
assert uninsured[15] > uninsured[16]
keep in 1/15
keep state uninsured
* column A holds the state names (domain A2:A16) and column B the rates (series B2:B16)
unab t15vars : *
assert "`t15vars'" == "state uninsured"
confirm string variable state
confirm numeric variable uninsured
* prose claim (R2-E5, 2026-12-08): Text: The first chart ranks the fifteen states with the highest uninsured rates
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 43_ch_13"
