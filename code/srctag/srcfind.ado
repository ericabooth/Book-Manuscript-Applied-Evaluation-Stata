*! version 2.0.8  Eric A. Booth and Elizabeth Teas  27dec2026
*! srcfind: find variables by their srctag source lineage
* 2.0.8  27dec2026  quotation marks in a tag are ignored in a search, letter case
*                   is ignored for accented letters too, and the text may begin
*                   with an apostrophe
* 2.0.7  27dec2026  saving() keeps the full name of a variable with accented
*                   letters, and takes a name that is not in the scanned folder
* 2.0.6  27dec2026  saving() keeps tags of any length
* 2.0.5  25dec2026  the links in values search values that contain a comma
* 2.0.4  10dec2026  plainer help
* 2.0.3  26nov2026  same version number as srctag
* 2.0.1  09nov2026  tag text may contain $
* 2.0.0  08aug2026  warehouse scan (dir()), structured-field search, exact/wildcard
*                   modes, untagged/not audits, saving() export, local() hand-off,
*                   tags/values subcommands
program define srcfind, rclass
    version 16.0

    * ---- subcommands: srcfind tags | srcfind values <charname> -----------
    gettoken first rest : 0, parse(" ,")
    if inlist(lower(`"`first'"'), "tags", "taglist") {
        srcfind_tags `rest'
        return add
        exit
    }
    if lower(`"`first'"') == "values" {
        srcfind_values `rest'
        return add
        exit
    }

    syntax [anything(name=pattern)] , [SOurce(string) CHar(name) All      ///
        UNTagged NOT noREPort EXact WILDcard CASEsensitive DIR(string)    ///
        INTO(name) LOCal(name) SAVing(string asis) PROFile]

    if "`exact'" != "" & "`wildcard'" != "" {
        di as err "srcfind: choose either exact or wildcard, not both"
        exit 198
    }
    * in Mata, because the macro processor cannot hold every tag text in
    * quotation marks (text that begins with an apostrophe, for example)
    mata: st_local("source", srcfind_plain(st_local("source") != "" ? ///
        st_local("source") : st_local("pattern")))
    if "`untagged'" != "" & (`: length local source' | "`all'" != "") {
        di as err "srcfind: untagged cannot be combined with a pattern or all"
        exit 198
    }
    if "`not'" != "" & !`: length local source' {
        di as err "srcfind: not requires a pattern to invert"
        exit 198
    }
    if "`not'" != "" & "`all'" != "" {
        di as err "srcfind: not cannot be combined with all"
        exit 198
    }
    * a name-type option cannot be handed on empty, so build it conditionally
    local chopt = cond("`char'" == "", "", "char(`char')")

    local mode "contains"
    if "`exact'"    != "" local mode "exact"
    if "`wildcard'" != "" local mode "wildcard"

    * ---- saving(): open the metadataset frame -----------------------------
    * One row per (selected variable, lineage characteristic); a selected
    * variable with no lineage rows (untagged) posts one row with empty
    * charname/value.  The file column is filled during a warehouse scan.
    local postopt ""
    if `"`saving'"' != "" {
        gettoken savefile saverest : saving, parse(",") qed(savequoted)
        if !`savequoted' mata: st_local("savefile", strtrim(st_local("savefile")))
        mata: st_local("saveodd", strofreal(strpos(st_local("savefile"), char(34)) > 0))
        if `saveodd' {
            di as err "srcfind: the file name in saving() may not contain a quotation mark"
            exit 198
        }
        local saverep = strtrim(subinstr(lower(`"`saverest'"'), ",", "", .))
        if !inlist("`saverep'", "", "replace") {
            di as err "srcfind: saving() takes a file name and, after a comma, replace"
            exit 198
        }
        tempname sfpost
        if `"`dir'"' != "" {
            * the file that saving() names cannot be one that the scan reads
            mata: st_local("scanned", strofreal(srcfind_infolder(st_local("savefile"), st_local("dir"))))
            if `scanned' {
                di as err `"srcfind: `macval(savefile)' is one of the files in dir(); give saving() another name"'
                exit 602
            }
        }
        * a frame, because a tag can be longer than postfile's str2045
        frame create `sfpost' str255 file str128 varname str128 charname strL value
        local postopt "post(`sfpost')"
    }

    * ---- warehouse scan: srcfind <pattern>, dir(folder) -------------------
    * Each .dta is opened in a scratch frame -- first observation only, so
    * the scan reads headers and characteristics without loading the data or
    * disturbing what is in memory.
    if `"`dir'"' != "" {
        local d `"`dir'"'
        if inlist(substr(`"`d'"', -1, 1), "/", "\") {
            local d = substr(`"`d'"', 1, strlen(`"`d'"') - 1)
        }
        capture local files : dir `"`d'"' files "*.dta"
        if _rc {
            di as err `"srcfind: dir(`dir') is not a directory that can be listed"'
            exit 601
        }
        tempname sf
        frame create `sf'
        local totn    = 0
        local nfiles  = 0
        local nskip   = 0
        local mfiles ""
        foreach f of local files {
            local ++nfiles
            capture frame `sf': use in 1 using `"`d'/`f'"', clear
            if _rc capture frame `sf': use `"`d'/`f'"', clear
            if _rc {
                local ++nskip
                if "`report'" != "noreport" ///
                    di as txt `"srcfind: skipped `f' (could not be read)"'
                continue
            }
            frame `sf' {
                srcfind_scan, source(`"`macval(source)'"') `chopt' `all'          ///
                    `untagged' `not' mode(`mode') `casesensitive' `report' ///
                    fileprefix(`"`f'"') `postopt'
            }
            if "`sfhits'" != "" {
                local totn = `totn' + `: word count `sfhits''
                local mfiles `"`mfiles' "`f'""'
            }
        }
        frame drop `sf'
        if "`report'" != "noreport" & `totn' == 0 ///
            di as txt "srcfind: no variables match in `nfiles' file(s)"
        if `"`saving'"' != "" {
            srcfind_savefinish `sfpost' `"`macval(savefile)'"' "`saverep'"
        }
        return scalar n      = `totn'
        return scalar nfiles = `nfiles'
        return local  files  `"`mfiles'"'
        exit 0
    }

    * ---- in-memory search -------------------------------------------------
    srcfind_scan, source(`"`macval(source)'"') `chopt' `all' `untagged' `not' ///
        mode(`mode') `casesensitive' `report' `postopt'
    local found "`sfhits'"

    if "`report'" != "noreport" & "`found'" == "" ///
        di as txt "srcfind: no variables match"
    local nf : word count `found'
    return local varlist "`found'"
    return scalar n = `nf'
    if "`into'"  != "" c_local `into'  "`found'"
    if "`local'" != "" c_local `local' "`found'"

    if `"`saving'"' != "" {
        srcfind_savefinish `sfpost' `"`macval(savefile)'"' "`saverep'"
    }

    if "`profile'" != "" {
        foreach v of local found {
            srctag show `v'
        }
    }
end

* ---- srcfind_savefinish: save the posted metadataset where asked ---------
program define srcfind_savefinish
    version 16.0
    args res target rep
    frame `res': quietly compress
    frame `res': local nr = _N
    * replace on a file that does not exist yet prints a stray
    * "(file ... not found)" note, so drop it then.  save adds .dta to a
    * name with no extension, so check the name save will write.
    local chk `"`macval(target)'"'
    if !regexm(`"`macval(chk)'"', "\.[^./\\]*$") {
        local chk `"`macval(chk)'.dta"'
    }
    capture confirm file `"`macval(chk)'"'
    if _rc local rep ""
    frame `res' {
        capture noisily save `"`macval(target)'"', `rep'
    }
    if _rc {
        di as err `"srcfind: saving(`macval(target)') could not be written"'
        exit 602
    }
    di as txt `"srcfind: metadataset saved to `macval(target)' (`nr' row(s))"'
end

* ---- srcfind_scan: match over the dataset in the CURRENT frame -----------
* Hands the matching varlist back through c_local sfhits and prints the
* report lines itself (prefixed with the file name during a warehouse scan).
* With post(), also posts one metadataset row per lineage characteristic of
* each selected variable.
program define srcfind_scan
    version 16.0
    syntax , [SOurce(string) CHar(name) All UNTagged NOT Mode(string) ///
        CASEsensitive noREPort FILEprefix(string) POST(name)]

    local hits ""
    local hdr = 0
    capture unab allv : *
    if _rc local allv ""
    foreach v of local allv {
        * candidate characteristics: char() when named; otherwise the v1
        * -source- slot plus every structured src_* field the variable has
        if "`char'" != "" {
            local cands "`char'"
        }
        else {
            local cands "source"
            local cn : char `v'[]
            foreach c of local cn {
                if substr("`c'", 1, 4) == "src_" local cands "`cands' `c'"
            }
        }
        local tagged = 0
        local mval ""
        local firstval ""
        local got = 0
        foreach c of local cands {
            local s : char `v'[`c']
            if !`: length local s' continue
            if !`tagged' {
                local firstval `"`macval(s)'"'
            }
            local tagged = 1
            if "`untagged'" != "" continue, break
            if "`all'" != "" {
                local mval `"`macval(s)'"'
                local got = 1
                continue, break
            }
            mata: st_local("ok", strofreal(srcfind_match(st_local("s"), ///
                st_local("source"), "`mode'", "`casesensitive'" != "")))
            if `ok' & !`got' {
                local mval `"`macval(s)'"'
                local got = 1
            }
        }
        * selection rule
        local sel = 0
        if "`untagged'" != "" local sel = !`tagged'
        else if "`all'" != "" {
            local sel = `got'
        }
        else {
            local sel = `got'
            if "`not'" != "" local sel = !`sel'
        }
        if !`sel' continue
        local hits "`hits' `v'"
        if "`report'" != "noreport" {
            if !`hdr' & `"`fileprefix'"' != "" {
                di as txt `"`fileprefix':"'
                local hdr = 1
            }
            local ind = cond(`"`fileprefix'"' == "", "", "  ")
            local gap = cond(strlen("`v'") > 15, " ", "")
            local vin : char `v'[source_vintage]
            if !`: length local vin' local vin : char `v'[src_vintage]
            * a -not- hit is tagged with something ELSE: show that, not a
            * misleading "(no source tag)"
            local dval `"`macval(mval)'"'
            if !`: length local dval' {
                local dval `"`macval(firstval)'"'
            }
            if !`: length local dval' {
                di as txt "`ind'" %-16s "`v'" "`gap'" as txt "(no source tag)"
            }
            else if `: length local vin' {
                di as txt "`ind'" %-16s "`v'" "`gap'" as res `"`macval(dval)'"' ///
                    as txt " (" as res `"`macval(vin)'"' as txt ")"
            }
            else {
                di as txt "`ind'" %-16s "`v'" "`gap'" as res `"`macval(dval)'"'
            }
        }
        if "`post'" != "" {
            local nrows = 0
            * the text goes through a scalar, because frame post expands
            * macros in its arguments a second time and would drop a $
            tempname tagtxt
            foreach c of local cands {
                local s : char `v'[`c']
                if !`: length local s' continue
                mata: st_strscalar("`tagtxt'", st_local("s"))
                frame post `post' (`"`fileprefix'"') ("`v'") ("`c'") (scalar(`tagtxt'))
                local ++nrows
            }
            foreach c in source_vintage source_notes {
                local s : char `v'[`c']
                if `: length local s' & "`char'" == "" {
                    mata: st_strscalar("`tagtxt'", st_local("s"))
                    frame post `post' (`"`fileprefix'"') ("`v'") ("`c'") (scalar(`tagtxt'))
                    local ++nrows
                }
            }
            if `nrows' == 0 frame post `post' (`"`fileprefix'"') ("`v'") ("") ("")
        }
    }
    local hits : list retokenize hits
    c_local sfhits "`hits'"
end

* ---- srcfind tags [, all nolinks] ----------------------------------------
* List the lineage characteristic NAMES in the data in memory, with the
* count of variables that have each.  -all- widens the sweep to every
* characteristic, not just source/source_* and src_*.
program define srcfind_tags, rclass
    version 16.0
    syntax [, All NOLinks]

    capture unab allv : *
    if _rc local allv ""
    local names ""
    foreach v of local allv {
        local cn : char `v'[]
        foreach c of local cn {
            if "`all'" == "" {
                if substr("`c'", 1, 4) != "src_" ///
                    & !inlist("`c'", "source", "source_vintage", "source_notes") continue
            }
            local kn : list posof "`c'" in names
            if `kn' {
                local cnt`kn' = `cnt`kn'' + 1
            }
            else {
                local names "`names' `c'"
                local kn : word count `names'
                local cnt`kn' = 1
            }
        }
    }
    local names : list retokenize names
    local ntags : word count `names'
    return scalar N_tags = `ntags'
    return local tags "`names'"
    if `ntags' == 0 {
        di as txt "srcfind tags: no source tags found"
        exit 0
    }
    di as txt "lineage tag names in memory  (n=" as res `ntags' as txt "):"
    local j = 0
    foreach c of local names {
        local ++j
        if "`nolinks'" == "" {
            di as txt "  " as res `"{stata "srcfind values `c'":`c'}"' ///
                as txt "  (tagged vars=" as res `cnt`j'' as txt ")"
        }
        else {
            di as txt "  " as res "`c'" as txt "  (tagged vars=" as res `cnt`j'' as txt ")"
        }
    }
end

* ---- srcfind values <charname> [, nolinks] -------------------------------
* List the distinct VALUES a lineage characteristic takes, with counts.
program define srcfind_values, rclass
    version 16.0
    syntax anything(name=cname) [, NOLinks]
    gettoken cname junk : cname
    confirm name `cname'

    capture unab allv : *
    if _rc local allv ""
    * Distinct values can contain spaces, so index them in numbered locals.
    local nvals = 0
    foreach v of local allv {
        local cv : char `v'[`cname']
        if !`: length local cv' continue
        local hit = 0
        forvalues j = 1/`nvals' {
            mata: st_local("same", strofreal(st_local("val`j'") == st_local("cv")))
            if `same' {
                local cnt`j' = `cnt`j'' + 1
                local hit = 1
                continue, break
            }
        }
        if !`hit' {
            local ++nvals
            local val`nvals' `"`macval(cv)'"'
            local cnt`nvals' = 1
        }
    }
    return scalar N_values = `nvals'
    if `nvals' == 0 {
        di as txt "srcfind values " as inp "`cname'" as txt ": no nonempty values found"
        exit 0
    }
    di as txt "distinct values of char[" as inp "`cname'" as txt "]  (n=" ///
        as res `nvals' as txt "):"
    forvalues j = 1/`nvals' {
        if "`nolinks'" == "" {
            local opt = cond("`cname'" == "source", "", ", char(`cname')")
            mata: st_local("lk", srcfind_link(st_local("val`j'")))
            di as txt "  " as res `"{stata `"srcfind `macval(lk)'`opt'"':`macval(val`j')'}"' ///
                as txt "  (vars=" as res `cnt`j'' as txt ")"
        }
        else {
            di as txt "  " as res `"`macval(val`j')'"' as txt "  (vars=" as res `cnt`j'' as txt ")"
        }
    }
end

mata:
// text without its quotation marks, compound ones included
string scalar srcfind_plain(string scalar s)
{
    string scalar t
    t = strtrim(s)
    if (substr(t, 1, 2) == char(96) + char(34) &
        substr(t, -2, 2) == char(34) + char(39)) t = substr(t, 3, strlen(t) - 4)
    return(strtrim(subinstr(t, char(34), "")))
}

// does the tag s match the pattern?  Quotation marks are ignored, as they are
// in the pattern
real scalar srcfind_match(string scalar s, string scalar pat,
    string scalar mode, real scalar cs)
{
    string scalar t, p
    t = subinstr(s, char(34), "")
    p = pat
    if (!cs) {
        t = ustrlower(t)
        p = ustrlower(p)
    }
    if (mode == "exact")    return(t == p)
    if (mode == "wildcard") return(strmatch(t, p))
    return(p == "" ? 1 : strpos(t, p) > 0)
}

// the quoted search text of a link: $ is escaped, and quotation marks and an
// apostrophe at the start are left out, so that the link can be clicked
string scalar srcfind_link(string scalar s)
{
    string scalar t
    t = subinstr(s, char(34), "")
    while (substr(t, 1, 1) == char(39)) t = substr(t, 2, .)
    return(char(34) + subinstr(t, char(36), char(92) + char(36)) + char(34))
}

// is this the name of a .dta file that exists in the folder?
real scalar srcfind_infolder(string scalar f, string scalar folder)
{
    string scalar g
    g = f
    if (pathsuffix(g) == "") g = g + ".dta"
    if (strlower(pathsuffix(g)) != ".dta" | !fileexists(g)) return(0)
    return(srcfind_fullname(g) == srcfind_fullname(folder + "/" + pathbasename(g)))
}

// a full file name in lower case: linked folders are followed, . and .. are
// worked out, and the two ways to store an accented letter do not count
string scalar srcfind_fullname(string scalar f)
{
    string scalar s, d, b, w
    s = f
    if (substr(f, 1, 2) == "~/") {
        stata("local srcfind_home : env HOME", 1)
        s = st_local("srcfind_home") + substr(f, 2, .)
    }
    w = pwd()
    pathsplit(pathresolve(w, s), d = "", b = "")
    // the last / matters: without it, _chdir() leaves out a .. at the end
    if (d != "") {
        if (_chdir(d + "/") == 0) d = pwd()
        (void) _chdir(w)
    }
    return(ustrlower(ustrnormalize(pathjoin(d, b), "nfc")))
}
end
