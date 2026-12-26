*! version 1.0.3  Eric A. Booth  27dec2026
*! rawsweep: manifest of an intake folder, with a PII flag per file
program define rawsweep, rclass
    version 16.0
    syntax , DIRectory(string) [PATterns(string) PII SAMple(integer 25) SAVing(string) replace clear]

    if (_N > 0 | c(k) > 0) & "`clear'" == "" {
        di as error "rawsweep builds the manifest as the dataset in memory;" ///
            " add {bf:clear} to discard the current data"
        exit 4
    }

    if "`patterns'" == "" local patterns "*.csv *.txt"
    * direxists() works on every OS; confirm file "dir/." fails on Windows
    mata: st_local("isdir", strofreal(direxists(st_local("directory"))))
    if !`isdir' {
        di as error `"rawsweep: directory not found: `directory'"'
        exit 601
    }

    mata: st_local("misread", strofreal(_rawsweep_misread("saving")))
    if `misread' {
        di as error "rawsweep: saving(): Stata reads a part of the name as a macro ($ or a left quote); use another name"
        exit 198
    }

    * the output is checked before the data in memory are touched
    if `"`saving'"' != "" {
        mata: st_local("out", pathsuffix(st_local("saving")) == "" ? ///
            st_local("saving") + ".csv" : st_local("saving"))
        if "`replace'" == "" confirm new file `"`out'"'
    }

    * each file once, in the order of the patterns; letter case is ignored
    tempname files
    mata: _rawsweep_list("`files'")
    if `nf' == 0 {
        mata: rmexternal("`files'")
        di as txt "rawsweep: no files matching (`patterns') in `directory'"
        return scalar files = 0
        return scalar flagged = 0
        exit
    }

    if `"`saving'"' != "" {
        mata: _rawsweep_same("`files'")
        if `same' {
            di as error `"rawsweep: saving(`saving') is one of the files in"' ///
                " the intake folder; choose another name"
            mata: rmexternal("`files'")
            exit 602
        }
    }

    preserve
    clear
    quietly {
        set obs `nf'
        mata: _rawsweep_names("`files'")
        gen str12  ext      = ""
        gen double bytes    = .
        gen long   pii_hits = .
    }
    quietly replace ext = lower(substr(filename, strrpos(filename, ".") + 1, .)) ///
        if strpos(filename, ".")
    local totflag = 0
    forvalues i = 1/`nf' {
        mata: st_local("fpath", st_local("directory") + "/" + st_sdata(`i', "filename"))
        quietly checksum `"`macval(fpath)'"'
        quietly replace bytes = r(filelen) in `i'
        if "`pii'" != "" {
            local hh 0
            mata: st_local("hh", strofreal(_rawsweep_scan(st_local("fpath"), `sample')))
            quietly replace pii_hits = `hh' in `i'
            if `hh' > 0 local ++totflag
        }
    }
    label variable filename "file in intake folder"
    label variable bytes    "size in bytes"
    if "`pii'" != "" label variable pii_hits "sampled rows with likely PII"

    di as txt _n "rawsweep: " as res `nf' as txt " file(s) in " as res `"`directory'"'
    quietly summarize bytes
    di as txt "  smallest " as res %12.0fc r(min) as txt "  largest " ///
        as res %12.0fc r(max) as txt " bytes"
    quietly count if bytes == 0
    if r(N) > 0 di as txt "  " as res r(N) as txt " zero-byte file(s):" ///
        " likely failed downloads"
    if "`pii'" != "" {
        di as txt "  files with likely PII in the first `sample' rows: " ///
            as res `totflag'
        if `totflag' > 0 {
            di as txt "  route those through the privacy gate"
            di as txt "  before anything else touches them."
        }
    }

    if `"`saving'"' != "" {
        quietly export delimited using `"`out'"', `replace'
        di as txt "  manifest written to " as res `"`saving'"'
    }
    restore, not
    return scalar files   = `nf'
    return scalar flagged = `totflag'
end

version 16.0
mata:
// names of the files that match any pattern, kept in Mata under the name mname
void _rawsweep_list(string scalar mname)
{
    string colvector all, pats, out
    real scalar i, j
    pointer(string matrix) scalar p
    all = dir(st_local("directory"), "files", "*")
    pats = tokens(st_local("patterns"))'
    out = J(0, 1, "")
    for (i = 1; i <= rows(pats); i++) {
        for (j = 1; j <= rows(all); j++) {
            if (strmatch(ustrlower(all[j]), ustrlower(pats[i]))) {
                if (!anyof(out, all[j])) out = out \ all[j]
            }
        }
    }
    st_local("nf", strofreal(rows(out)))
    rmexternal(mname)          // left behind when an earlier run was stopped
    p = crexternal(mname)
    *p = out
}

void _rawsweep_names(string scalar mname)
{
    string colvector f
    f = *findexternal(mname)
    (void) st_addvar("str" + strofreal(max((200, max(strlen(f))))), "filename")
    st_sstore(., "filename", f)
    rmexternal(mname)
}

// Does Stata read a part of the text in local macro n as a macro of its own?
// A file name with such a part would lead to another file.
real scalar _rawsweep_misread(string scalar n)
{
    if (_stata("local _rs_v " + char(96) + char(34) + char(96) + n + char(39) + char(34) + char(39), 1)) return(1)
    return(st_local("_rs_v") != st_local(n))
}

// is the output file one of the files swept? An earlier manifest does not count.
void _rawsweep_same(string scalar mname)
{
    string colvector f
    string scalar out, one, line
    real scalar i, fh
    f = *findexternal(mname)
    out = st_local("out")
    st_local("same", "0")
    if (!fileexists(out)) return
    fh = _fopen(out, "r")
    if (fh >= 0) {
        line = fget(fh)
        fclose(fh)
        if (line == "filename,ext,bytes,pii_hits") return
    }
    for (i = 1; i <= rows(f); i++) {
        if (ustrlower(ustrnormalize(f[i], "nfc")) == ustrlower(ustrnormalize(pathbasename(out), "nfc"))) {
            one = st_local("directory") + "/" + f[i]
            if (cat(one) == cat(out)) st_local("same", "1")
        }
    }
}

real scalar _rawsweep_scan(string scalar path, real scalar maxrows)
{
    real scalar fh, i, j, hits, hit
    string scalar line
    string rowvector pats
    pats = ("(?<![0-9])[0-9]{3}-[0-9]{2}-[0-9]{4}(?![0-9])",
            "(\+?1[-\. ])?(\(?[0-9]{3}\)?[-\. ]|\([0-9]{3}\))[0-9]{3}[-\. ][0-9]{4}",
            "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}",
            "(?<![0-9])(0?[1-9]|1[0-2])[/-](0?[1-9]|[12][0-9]|3[01])[/-](19|20)[0-9]{2}(?![0-9])",
            "(?i)\b[0-9]{1,5} [A-Za-z]+( [A-Za-z]+)? (Street|St|Avenue|Ave|Road|Rd|Drive|Dr|Lane|Ln|Boulevard|Blvd|Court|Ct)\b",
            "(?i)\b(MRN|SSN|ID|Case)[#: ]+[0-9]{4,}\b")
    fh = _fopen(path, "r")
    if (fh < 0) return(0)
    hits = 0
    for (i = 1; i <= maxrows; i++) {
        line = fget(fh)
        if (line == J(0,0,"")) break
        line = subinstr(line, char(0), "")   // UTF-16 text reads as plain text
        hit = 0
        for (j = 1; j <= cols(pats); j++) {
            if (ustrregexm(line, pats[j])) hit = 1
        }
        hits = hits + hit
    }
    fclose(fh)
    return(hits)
}
end
