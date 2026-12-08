*==============================================================================*
* staar_build_slice.do  --  Appendix D, Example D.2 (the rebuild path)
* Rebuilds staar_slice.csv, the extract that staar_redesign.do reads, from the
* full Education Data Center files. You need this file only to check the
* extract or to extend it; staar_redesign.do runs it when you set its local
* rebuild to 1.
*
* Data: Texas STAAR results, 2012-2025 (no 2020 administration), from the
*   Education Data Center's State Assessment Data Repository, version 3.1,
*   which republishes the Texas Education Agency's files in one layout.
*   Education Data Center (2026). State Assessment Data Repository
*   (Version 3.1). Retrieved December 5, 2026, from https://www.zelma.ai.
*   One public zip, about 470 MB (7.0 GB unzipped, of which the 13 yearly
*   files read here take 5.3 GB). No key or account:
*   https://storage.googleapis.com/edc-education-exports/3.1/edc-3.1-texas.zip
*
* Run from this folder:  do staar_build_slice.do
* Output: staar_slice.csv (176,819 rows). Memory: each yearly CSV is read one
*   at a time, only the needed columns, and filtered before the next one
*   loads; under 4 GB of RAM is enough.
*==============================================================================*
version 16
set varabbrev off

*--- 1. Get the files (first run only) ----------------------------------------*
local zip "edc-3.1-texas.zip"
local url "https://storage.googleapis.com/edc-education-exports/3.1/`zip'"
capture confirm file "edc-3.1-texas-2025.csv"
if _rc {
    capture confirm file "`zip'"
    if _rc copy "`url'" "`zip'"
    unzipfile "`zip'", replace
}

*--- 2. Read each year, keep only the slice the question needs ----------------*
* One file per spring; 2020 has none (no STAAR administration that year).
* Columns 4-34 hold the year, level, school, test, subject, grade, group,
* and proficiency fields; reading only those keeps each import small.
tempfile master
clear
save "`master'", emptyok
local years 2012 2013 2014 2015 2016 2017 2018 2019 2021 2022 2023 2024 2025
foreach y of local years {
    import delimited using "edc-3.1-texas-`y'.csv", varnames(1) ///
        colrange(4:34) stringcols(_all) case(lower) clear
    keep if datalevel == "School"
    keep if inlist(gradelevel, "G04", "G08")
    keep if studentsubgroup == "All Students"
    keep if assmtname == "STAAR - English"
    keep if inlist(subject, "ela", "math")
    keep schyear stateassignedschid schname subject gradelevel ///
        proficientorabove_percent
    append using "`master'"
    save "`master'", replace
}

*--- 3. Save the extract in a fixed order ------------------------------------*
* Sorting on every column fixes the row order, so a rebuild writes the same
* file, byte for byte, as the copy in staar_slice.zip.
order schyear stateassignedschid schname gradelevel subject ///
    proficientorabove_percent
sort schyear stateassignedschid gradelevel subject schname ///
    proficientorabove_percent
assert _N == 176819
export delimited using "staar_slice.csv", replace
