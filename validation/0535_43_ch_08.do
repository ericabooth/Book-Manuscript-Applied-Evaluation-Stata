* ----------------------------------------------------------------------------
* Validation script 0535: 43_ch_08
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 229 (Chapter 11)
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

* ==================== The block as printed =========================
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("A1:K1") ///
    bgcolor("#1F3864") fgcolor("#FFFFFF") bold ///
    font("Arial") fontsize(12)
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("E2:E52") ///
    numfmt(`""$"#,##0"')
googlesheets format using "$SS", ///
    sheet("CHR states 2025") range("H2:H52") numfmt("0.0")

* ==================== Checks on what the text says =================
preserve
capture noisily {
* check (R2-E5, 2026-12-08): what the text says about this block's result
* format stores nothing itself, so r() holds the status and result of its internal helper call for the last format line, read them first
local fmtst `"`r(status)'"'
local fmtct `"`r(content)'"'
assert `"`fmtst'"' == "ok"
* the last line put a number format on H2:H52 of the main tab
assert strpos(`"`fmtct'"', "formatted_range='CHR states 2025'!H2:H52") > 0
assert strpos(`"`fmtct'"', "fields=userEnteredFormat.numberFormat") > 0
* the fixed ranges fit the data: 11 header cells (A1:K1) and 51 data rows (rows 2 to 52)
assert c(k) == 11 & _N == 51
* income is column E and the uninsured rate column H, both numeric, so the number formats land on them
unab fmtvars : *
local fmtv5 : word 5 of `fmtvars'
local fmtv8 : word 8 of `fmtvars'
assert "`fmtv5'" == "median_income" & "`fmtv8'" == "uninsured"
confirm numeric variable median_income uninsured
* prose claim (R2-E5, 2026-12-08): Text: income reads as dollars and the uninsured rate shows one decimal
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'

display as result "VALIDATION PASSED: 43_ch_08"
