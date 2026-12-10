*! dsload 1.0.0  load project controls + verify paths
program define dsload
    version 16
    syntax using/, [Controls(string) Verify]
    // `using' contains the data path; `controls'
    // the settings file; `verify' is a flag.
    confirm file `"`using'"'
    if "`controls'" != "" run `"`controls'"'
    use `"`using'"', clear
    if "`verify'" != "" assert _N > 0
end
