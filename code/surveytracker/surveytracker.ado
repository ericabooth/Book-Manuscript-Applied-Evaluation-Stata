*! version 1.0.3  Eric A. Booth  27dec2026
*! surveytracker: launch-day metadata snapshot, one wave per block, appended to a running tracker
program define surveytracker, rclass
    version 16.0
    syntax using/ , WAVE(string) [VARlist(varlist)]

    if "`varlist'" == "" {
        quietly ds
        local varlist `r(varlist)'
    }
    local nv : word count `varlist'
    if `nv' == 0 {
        di as error "surveytracker: no variables in memory to log"
        exit 111
    }

    * the name as Stata saves it: .dta is added when there is no extension
    mata: st_local("trk", pathsuffix(st_local("using")) == "" ? ///
        st_local("using") + ".dta" : st_local("using"))

    * refuse loudly if the file is not a tracker, or this wave is already logged
    capture confirm file `"`macval(trk)'"'
    local exists = (_rc == 0)
    if !inlist(_rc, 0, 601) confirm file `"`macval(trk)'"'
    preserve
    if `exists' {
        quietly use `"`macval(trk)'"', clear
        capture confirm string variable wave varname varlab vallabname ///
            vallabtext vtype vformat, exact
        if _rc {
            di as error `"surveytracker: `macval(using)' is not a tracker file"' ///
                " (a tracker has the variables wave, varname, varlab," ///
                " vallabname, vallabtext, vtype, and vformat)"
            exit 198
        }
        quietly count if wave == `"`macval(wave)'"'
        if r(N) > 0 {
            di as error `"surveytracker: wave "`wave'" is already logged in `macval(using)';"' ///
                " a snapshot is a record, not a draft. Remove its rows deliberately" ///
                " if it must be redone."
            exit 110
        }
        restore, preserve
    }

    * build the snapshot rows from the data in memory, then
    * append to the tracker (create on first use)
    mata: _surveytracker_snap()
    if `exists' {
        quietly append using `"`macval(trk)'"'
        quietly sort wave varname
        quietly save `"`macval(trk)'"', replace
    }
    else quietly save `"`macval(trk)'"'
    restore

    di as txt "surveytracker: logged " as res `nv' as txt " variable(s) as wave " ///
        as res `"`wave'"' as txt " in " as res `"`macval(using)'"'
    di as txt "diff waves with {bf:cxchangelog} when the next wave arrives."
    return scalar vars = `nv'
    return local wave `"`wave'"'
end

version 16.0
mata:
// replace the data in memory (preserved by the caller) with one row per variable
void _surveytracker_snap()
{
    string rowvector v, names
    string colvector t
    string matrix M
    real colvector x
    real rowvector w
    real scalar i, j, len

    v = tokens(st_local("varlist"))
    M = J(cols(v), 7, "")
    for (i = 1; i <= cols(v); i++) {
        M[i, 1] = st_local("wave")
        M[i, 2] = v[i]
        M[i, 3] = st_varlabel(v[i])
        M[i, 6] = st_vartype(v[i])
        M[i, 7] = st_varformat(v[i])
        if (st_isnumvar(v[i])) M[i, 4] = st_varvaluelabel(v[i])
        if (M[i, 4] != "") {
            if (st_vlexists(M[i, 4])) {
                // the whole label definition, so an option nobody chose is logged
                st_vlload(M[i, 4], x, t)
                for (j = 1; j <= rows(x); j++) {
                    M[i, 5] = M[i, 5] + (j > 1 ? "; " : "") +
                        strofreal(x[j], "%12.0g") + "=" + t[j]
                }
            }
        }
    }
    names = ("wave", "varname", "varlab", "vallabname", "vallabtext",
             "vtype", "vformat")
    w = (40, 32, 80, 32, 244, 12, 12)
    stata("drop _all")
    st_addobs(rows(M))
    for (j = 1; j <= 7; j++) {
        len = max((w[j], max(strlen(M[., j]))))
        (void) st_addvar(len > 2045 ? "strL" : "str" + strofreal(len), names[j])
        st_sstore(., names[j], M[., j])
    }
}
end
