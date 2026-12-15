* ----------------------------------------------------------------------------
* Validation script 0156: 22_ch_08b
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 298 (Chapter 4)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* -- setup for this block
python: open('sieve.py', 'w').write('# sieve.py: stream a rate file and keep only some billing codes\nimport gzip, io, sys, urllib.request, ijson\nfrom sfi import Data\n\nurl, keep, rows = sys.argv[1], set(sys.argv[2:]), []\nwith urllib.request.urlopen(url) as r:\n    src = io.BufferedReader(r)\n    if src.peek(2)[:2] == b"\\x1f\\x8b":    # gzip, whatever the name\n        src = gzip.GzipFile(fileobj=src)  # decompress in memory\n    for item in ijson.items(src, "in_network.item", use_float=True):\n        if item["billing_code"] in keep:  # the sieve\n            for nr in item["negotiated_rates"]:\n                for p in nr["negotiated_prices"]:\n                    rows.append([item["billing_code"],\n                        p["negotiated_type"], p["negotiated_rate"]])\nData.addVarStr("code", 8)\nData.addVarStr("ntype", 12)\nData.addVarDouble("rate")\nData.addObs(len(rows))\nData.store(["code", "ntype", "rate"], None, rows)')

* ==================== The block as printed =========================
clear
local u "https://raw.githubusercontent.com/CMSgov"
local u "`u'/price-transparency-guide/master/examples"
local f "in-network-rates-all-negotiated-types-sample.json"
python script sieve.py, args("`u'/in-network-rates/`f'" 27447 99285)
list, sepby(code) noobs

* ==================== Checks on what the text says =================
assert _N == 4
assert code[1] == "27447" & ntype[1] == "fee schedule" & rate[1] == 8500
assert code[2] == "27447" & ntype[2] == "negotiated" & rate[2] == 12000
* the text: 75.5 is a percentage of billed charges
assert code[3] == "99285" & ntype[3] == "percentage" & rate[3] == 75.5
assert code[4] == "99285" & ntype[4] == "negotiated" & rate[4] == 2500

display as result "VALIDATION PASSED: 22_ch_08b"
