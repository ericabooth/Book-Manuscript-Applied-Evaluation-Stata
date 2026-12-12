* ----------------------------------------------------------------------------
* Validation script 0540: 43_ch_10__claim1
* Book: LaTeXBookCode/src/chapters/43_ch11.tex, line 257 (Chapter 11)
* Claim: text: N3 holds the rounded mean as a number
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
ssc install ftools, replace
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

* ==================== The block as printed =========================
quietly summarize uninsured
local want = round(r(mean), .1)
tempname _wf
file open `_wf' using "gsread.py", write replace text
file write `_wf' `"import sys"' _n
file write `_wf' `"sys.path.insert(0, sys.argv[1])"' _n
file write `_wf' `"import googlesheets_helper as h"' _n
file write `_wf' `"h._ensure_libs(True)"' _n
file write `_wf' `"creds = h.get_credentials(sys.argv[2], sys.argv[3])"' _n
file write `_wf' `"svc = h.get_service(creds, "sheets", "v4")"' _n
file write `_wf' `"sid = h.parse_spreadsheet_id(sys.argv[4])"' _n
file write `_wf' `"q = chr(39)"' _n
file write `_wf' `"rngs = [q + "CHR states 2025" + q + "!" + r for r in sys.argv[6:]]"' _n
file write `_wf' `"fl = "sheets.data(startRow,startColumn,rowData.values(userEnteredFormat,formattedValue,userEnteredValue,effectiveValue))""' _n
file write `_wf' `"resp = svc.spreadsheets().get(spreadsheetId=sid, ranges=rngs, includeGridData=True, fields=fl).execute()"' _n
file write `_wf' `"cols = "ABCDEFGHIJKLMNOPQRSTUVWXYZ""' _n
file write `_wf' `"def hx(c):"' _n
file write `_wf' `"    return "%02X%02X%02X" % tuple(int(round(255 * c.get(k, 0))) for k in ("red", "green", "blue"))"' _n
file write `_wf' `"def kv(x):"' _n
file write `_wf' `"    if not x:"' _n
file write `_wf' `"        return ["", ""]"' _n
file write `_wf' `"    k = sorted(x.keys())[0]"' _n
file write `_wf' `"    return [k, str(x[k])]"' _n
file write `_wf' `"out = open(sys.argv[5], "w")"' _n
file write `_wf' `"for sh in resp.get("sheets", []):"' _n
file write `_wf' `"    for d in sh.get("data", []):"' _n
file write `_wf' `"        r0 = d.get("startRow", 0)"' _n
file write `_wf' `"        c0 = d.get("startColumn", 0)"' _n
file write `_wf' `"        for i, row in enumerate(d.get("rowData", [])):"' _n
file write `_wf' `"            for j, v in enumerate(row.get("values", [])):"' _n
file write `_wf' `"                f = v.get("userEnteredFormat", {})"' _n
file write `_wf' `"                t = f.get("textFormat", {})"' _n
file write `_wf' `"                bg = hx(f["backgroundColor"]) if "backgroundColor" in f else "none""' _n
file write `_wf' `"                fg = hx(t["foregroundColor"]) if "foregroundColor" in t else "none""' _n
file write `_wf' `"                nf = f.get("numberFormat", {}).get("pattern", "")"' _n
file write `_wf' `"                cell = cols[c0 + j] + str(r0 + i + 1)"' _n
file write `_wf' `"                fields = [cell, bg, fg, str(t.get("bold", False)), str(t.get("fontFamily", "")), str(t.get("fontSize", "")), nf, v.get("formattedValue", "")]"' _n
file write `_wf' `"                fields = fields + kv(v.get("userEnteredValue")) + kv(v.get("effectiveValue"))"' _n
file write `_wf' `"                out.write("|".join(fields) + chr(10))"' _n
file write `_wf' `"out.close()"' _n
file close `_wf'
findfile googlesheets_helper.py
local _hdir = substr(`"`r(fn)'"', 1, strrpos(`"`r(fn)'"', "/") - 1)
capture erase gsn3.txt
quietly shell python3 "gsread.py" "`_hdir'" "$GS_CLIENT" "$GS_TOKEN" "$SS" "gsn3.txt" N3
confirm file gsn3.txt


* ==================== Checks on what the text says =================
mata: _F = cat("gsn3.txt"); _k = select(_F, substr(_F, 1, 3) :== "N3|")
mata: st_local("l3", rows(_k) ? _k[1] : "")
mata: assert(ustrregexm(st_local("l3"), `"^[^|]*\|[^|]*\|[^|]*\|[^|]*\|[^|]*\|[^|]*\|[^|]*\|[^|]*\|([^|]*)\|([^|]*)\|([^|]*)\|([^|]*)$"'))
mata: st_local("n3uk", ustrregexs(1)); st_local("n3uv", ustrregexs(2))
mata: st_local("n3ek", ustrregexs(3)); st_local("n3ev", ustrregexs(4))
display `"n3: entered ``n3uk'' ``n3uv'', computed ``n3ek'' ``n3ev''"'
assert "`n3uk'" == "numberValue" & "`n3ek'" == "numberValue"
assert abs(real("`n3uv'") - `want') < 1e-9

display as result "VALIDATION PASSED: 43_ch_10__claim1"
