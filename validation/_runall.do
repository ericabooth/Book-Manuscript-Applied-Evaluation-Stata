* ----------------------------------------------------------------------------
* _runall.do: run every validation script in book order, each in a new Stata
* session started in a new empty folder, and report every script that does
* not pass.
*
*   cd ".../validation"
*   do _runall.do                 every script
*   do _runall.do 0113 0188       scripts 0113 to 0188 only
*
* It does what run_all.sh does, from inside Stata: each script is copied with
* its companion files (NNNN_<block>.*.txt) into a new folder that holds an
* empty profile.do and sysprofile.do. On macOS and Linux that folder is also
* HOME for the session, and on every system the scripts point Stata's package
* folders into it, so no packages or data carry over and a profile.do in your
* home folder does not run (one in Stata's own folder still would). Unlike
* run_all.sh, it goes on after a
* failure, keeps the failing script's folder, and lists every failure at the
* end, with the path to its log. The results are also written to
* bookval_runall_<release>.txt in Stata's temporary folder.
*
* The Stata it starts is the one running this file. If it cannot find that
* executable, set the environment variable STATA to its full path before
* starting Stata. The Python, shell, and R scripts need python3 (python on
* Windows), bash, and Rscript on the PATH. On Windows the shell scripts are
* listed as not run, and the Python scripts that run a shell block skip it.
* The optional settings in README.md (CENSUSKEY, BLSKEY, GS_CLIENT, ...) are
* read from the environment Stata was started in.
* Tested on StataNow 19.5 (MP) and Stata 16.1 (MP), macOS.
* ----------------------------------------------------------------------------
version 16
args first last
if "`first'" == "" local first 0000
if "`last'" == ""  local last 9999
local first = substr("000`first'", -4, 4)     // 113 is read as 0113
local last  = substr("000`last'", -4, 4)

* The validation folder: the current folder, or BOOKROOT/validation
local here "`c(pwd)'"
capture confirm file "`here'/bookblocks.py"
if _rc {
    local br : env BOOKROOT
    local here "`br'/validation"
    capture confirm file "`here'/bookblocks.py"
    if _rc {
        display as error "start _runall.do from the validation folder (or set BOOKROOT)"
        exit 601
    }
}
mata: pathsplit(st_local("here"), root = "", tail = "")
mata: st_local("bookroot", root)
local win = c(os) == "Windows"

* The Stata executable for the new sessions
local stata : env STATA
if `"`stata'"' == "" {
    local sd "`c(sysdir_stata)'"
    if c(MP)      local cands "mp"
    else if c(SE) local cands "se"
    else          local cands "be ic"
    foreach e of local cands {
        local E = upper("`e'")
        * console Stata on macOS reports c(os) "Unix", so the app bundle is
        * tried on every system but Windows
        if `win' local try `""`sd'Stata`E'-64.exe""'
        else {
            local app "`sd'Stata`E'.app/Contents/MacOS"
            local try `""`app'/stata-`e'" "`app'/stata" "`sd'stata-`e'" "`sd'stata""'
        }
        foreach t of local try {
            if `"`stata'"' == "" {
                capture confirm file `"`t'"'
                if !_rc local stata `"`t'"'
            }
        }
    }
}
capture confirm file `"`stata'"'
if _rc {
    display as error "cannot find the Stata executable; set the environment variable STATA to its path"
    exit 601
}
local keep : env KEEP

* The scripts, in book order
local all : dir "`here'" files "*", respectcase
local todo
foreach f of local all {
    if !ustrregexm("`f'", "^([0-9]{4})_.*\.(do|py|sh|R)$") continue
    local n = ustrregexs(1)
    if "`n'" < "`first'" | "`n'" > "`last'" continue
    local todo `todo' `f'
}
local todo : list sort todo
local tmp "`c(tmpdir)'"
if !inlist(substr("`tmp'", -1, 1), "/", "\") local tmp "`tmp'/"
local resf "`tmp'bookval_runall_`c(stata_version)'.txt"
tempname out
file open `out' using "`resf'", write text replace
file write `out' "Validation run on Stata `c(stata_version)', `c(current_date)' `c(current_time)'" _n
display as text "Running " wordcount("`todo'") " scripts with " `"`stata'"'
display as text "Book folder: `bookroot'"

* A script's result: its VALIDATION SKIPPED line, "pass", or "" (read line
* by line, since logs hold unbalanced compound quotes)
capture mata: mata drop _rv_result()
mata:
string scalar _rv_result(string scalar f)
{
    string colvector L
    real scalar i
    if (!fileexists(f)) return("")
    L = subinstr(cat(f), char(13), "")
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 18) == "VALIDATION SKIPPED") return(subinstr(subinstr(L[i], char(34), "'"), char(96), "'"))
    }
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 17) == "VALIDATION PASSED") return("pass")
    }
    return("")
}
end

local npass 0
local nskip 0
local nfail 0
local nnot 0
local fails
local mock 0
local env `"BOOKROOT="`bookroot'" STATA="`stata'" PYTHONDONTWRITEBYTECODE=1"'
local realhome : env HOME
foreach f of local todo {
    local stem = substr("`f'", 1, strrpos("`f'", ".") - 1)
    local ext  = substr("`f'", strrpos("`f'", ".") + 1, .)
    local d "`tmp'bookval_`stem'"
    if `win' capture shell rmdir /s /q "`d'"
    else     capture shell rm -rf "`d'"
    * a folder from an earlier run that could not be removed (a file in it is
    * still open in another program) is reported as a failure, not reused
    capture mkdir "`d'"
    local fresh = _rc == 0
    if `fresh' {
        copy "`here'/`f'" "`d'/`f'"
        foreach p in profile sysprofile {
            tempname pf
            file open `pf' using "`d'/`p'.do", write text replace
            file close `pf'
        }
        local comp : dir "`here'" files "`stem'.*.txt", respectcase
        foreach c of local comp {
            copy "`here'/`c'" "`d'/`c'"
        }
    }
    * the Chapter 3 authentication examples call a local stand-in API
    if !`mock' & `fresh' {
        if strpos(fileread("`here'/`f'"), "127.0.0.1:8765") {
            if `win' winexec python "`here'/mock_api.py" 8765 "`tmp'bookval_mock.log"
            else     shell python3 "`here'/mock_api.py" 8765 "`tmp'bookval_mock.log" > /dev/null 2>&1 &
            sleep 1000
            local mock 1
        }
    }
    local ran 1
    if !`fresh' local ran 0
    else if `win' {
        * set "NAME=value" keeps characters such as & in a path as text
        if "`ext'" == "do"      shell cd /d "`d'" && set "BOOKROOT=`bookroot'" && "`stata'" /e do "`f'"
        else if "`ext'" == "py" shell cd /d "`d'" && set "BOOKROOT=`bookroot'" && set "STATA=`stata'" && python -I -B "`f'" > "`stem'.log" 2>&1
        else if "`ext'" == "R"  shell cd /d "`d'" && Rscript "`f'" > "`stem'.log" 2>&1
        else local ran 0
    }
    else {
        * each script gets an empty HOME, which would hide Python packages
        * installed with pip install --user; link the user's package folders in
        if `fresh' {
            shell [ -d "`realhome'/Library/Python" ] && mkdir -p "`d'/Library" && ln -s "`realhome'/Library/Python" "`d'/Library/Python"
            shell [ -d "`realhome'/.local/lib" ] && mkdir -p "`d'/.local" && ln -s "`realhome'/.local/lib" "`d'/.local/lib"
        }
        if "`ext'" == "do"      shell cd "`d'" && HOME="`d'" `env' "`stata'" -b do "`f'" > /dev/null 2>&1
        else if "`ext'" == "sh" shell cd "`d'" && HOME="`d'" `env' bash "`f'" > "`stem'.log" 2>&1
        else if "`ext'" == "py" shell cd "`d'" && HOME="`d'" `env' python3 -I -B "`f'" > "`stem'.log" 2>&1
        else if "`ext'" == "R"  shell cd "`d'" && `env' Rscript "`f'" > "`stem'.log" 2>&1
    }
    local log "`d'/`stem'.log"
    mata: st_local("got", _rv_result(st_local("log")))
    if !`fresh' {
        local res "FAIL  could not make a new empty folder `d' (close any program using it, then rerun)"
        local ++nfail
        local fails `fails' `stem'
    }
    else if !`ran' {
        local res "not run (needs bash)"
        local ++nnot
    }
    else if substr(`"`got'"', 1, 18) == "VALIDATION SKIPPED" {
        local res `"skip  `got'"'
        local ++nskip
    }
    else if `"`got'"' == "pass" {
        local res "pass"
        local ++npass
    }
    else {
        local res "FAIL  log: `log'"
        local ++nfail
        local fails `fails' `stem'
    }
    display as text "`stem'" _col(44) `"`res'"'
    file write `out' "`stem'" _tab `"`res'"' _n
    if "`keep'" != "1" & !strpos("`res'", "FAIL") {
        if `win' capture shell rmdir /s /q "`d'"
        else     capture shell rm -rf "`d'"
    }
}
if `mock' {
    if `win' capture shell python -c "import urllib.request as u; u.urlopen('http://127.0.0.1:8765/quit', timeout=5)"
    else     capture shell pkill -f "mock_api.py 8765"
}

display _n as result "`npass' passed, `nskip' skipped, `nfail' failed" ///
    cond(`nnot', ", `nnot' not run", "")
file write `out' "`npass' passed, `nskip' skipped, `nfail' failed, `nnot' not run" _n
file close `out'
if `nfail' {
    display as error "Failed: `fails'"
    display as text "Each failing script's folder and log are kept under `tmp'"
}
display as text "Results: `resf'"
if `npass' + `nskip' + `nfail' == 0 {
    display as error "No script has a number from `first' to `last'."
    exit 601
}
display as result "RUNALL DONE: `npass' passed, `nskip' skipped, `nfail' failed" ///
    cond(`nnot', ", `nnot' not run", "")
