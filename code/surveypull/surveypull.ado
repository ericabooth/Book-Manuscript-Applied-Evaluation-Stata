*! version 1.0.3  Eric A. Booth  27dec2026
*! surveypull: platform-aware survey downloads built on webapi (REDCap live; Qualtrics dry-run)
program define surveypull, rclass
    version 16.0
    gettoken sub 0 : 0, parse(" ,")
    if !inlist("`sub'", "redcap", "qualtrics") {
        di as error "surveypull: first word must be {bf:redcap} or {bf:qualtrics}"
        exit 198
    }

    if "`sub'" == "redcap" {
        syntax , URL(string) TOKen(string) [CONtent(string) SAVing(string) DRYrun replace clear]
        if "`content'" == "" local content record
        * REDCap reads its parameters as form fields, and webapi reads a JSON
        * reply, so the call names both formats.
        local hdr "Content-Type:application/x-www-form-urlencoded"
        local body "token=`token'&content=`content'&format=json"
        local cmd `"webapi post using "`url'", headers("`hdr'") body("`body'")"'
        if "`clear'" != "" local cmd `"`cmd' clear"'
        return local cmd `"`cmd'"'
        local save ""
        if `"`saving'"' != "" {
            local save `"save "`macval(saving)'"`=cond("`replace'"!="",", replace","")'"'
        }
        return local save `"`macval(save)'"'
        if "`dryrun'" != "" {
            di as txt "surveypull (dry run): the call it would make:"
            di as res `"  webapi post using "`url'", ///"'
            di as res `"      headers("`hdr'") ///"'
            di as res `"      body("`body'")`=cond("`clear'"!=""," clear","")'"'
            if `"`save'"' != "" {
                di as res `"  `macval(save)'"'
            }
            exit
        }
        capture which webapi
        if _rc {
            di as error "surveypull: needs {bf:webapi} " ///
                "(ssc install webapi); or add {bf:dryrun}"
            exit 111
        }
        * an existing file is found before the request is sent
        if `"`saving'"' != "" & "`replace'" == "" {
            mata: st_local("out", pathsuffix(st_local("saving")) == "" ? ///
                st_local("saving") + ".dta" : st_local("saving"))
            confirm new file `"`macval(out)'"'
        }
        `cmd'
        return scalar N = _N
        if `"`save'"' != "" {
            save `"`macval(saving)'"', `replace'
        }
        di as txt "surveypull: " as res _N as txt " records pulled from REDCap"
    }

    if "`sub'" == "qualtrics" {
        syntax , DATAcenter(string) TOKen(string) SURvey(string) [DRYrun]
        local base "https://`datacenter'.qualtrics.com/API/v3/surveys/`survey'/export-responses"
        local c1 `"webapi post using "`base'", body({"format":"csv"}) headers(X-API-TOKEN:`token')"'
        local c2 `"webapi get using "`base'/{progressId}", headers(X-API-TOKEN:`token') clear"'
        local c3 `"curl -OJ -H "X-API-TOKEN: `token'" "`base'/{fileId}/file"   (returns a zip)"'
        return local cmd1 `"`c1'"'
        return local cmd2 `"`c2'"'
        return local cmd3 `"`c3'"'
        di as txt "surveypull (Qualtrics is a three-step export;" ///
            " dry run prints the exact calls):"
        * the calls are printed through two locals so that no line runs past
        * 80 characters and wraps mid-word; r(cmd1)-r(cmd3) hold them in full
        di as txt "  0. define the two locals the calls use:"
        di as res `"     local base "https://`datacenter'.qualtrics.com/API/v3/surveys/`survey'""'
        di as res `"     local base "\`base'/export-responses""'
        di as res `"     local hdr "X-API-TOKEN:`token'""'
        di as txt "  1. request the export:"
        di as res `"     webapi post using "\`base'", body({"format":"csv"}) headers(\`hdr')"'
        di as txt "  2. poll until percentComplete = 100, using the progressId step 1 returns:"
        di as res `"     webapi get using "\`base'/{progressId}", headers(\`hdr') clear"'
        di as txt "  3. download the finished file, using the fileId step 2 returns:"
        di as res `"     shell curl -OJ -H "\`hdr'" "\`base'/{fileId}/file""'
        di as txt "     (the download is a zip file)"
        di as txt "surveypull will run these steps once webapi can download a zip file;"
        di as txt "for now it prints the calls for you to run."
        if "`dryrun'" == "" di as txt "(nothing was sent: Qualtrics support is dry-run only in this version)"
    }
end
