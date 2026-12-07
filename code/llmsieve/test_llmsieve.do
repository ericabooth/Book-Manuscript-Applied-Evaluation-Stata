* test_llmsieve.do -- behavioral contract for llmsieve
* run it from this folder: stata-se -b do test_llmsieve.do
* (swap stata-se for your executable), then look for ALL TESTS PASSED
clear all
* when run from code/, look for the command in the llmsieve subfolder
capture confirm file "llmsieve.ado"
if _rc adopath ++ "`c(pwd)'/llmsieve"
else    adopath ++ "`c(pwd)'"
set varabbrev off

* --- (1) known distances ---------------------------------------------------
clear
input str20 a str20 b
"kitten"   "sitting"
"transport" "transport"
"abc"      "xyz"
""         ""
"health"   "wealth"
end
llmsieve a b, gendelta(d) genflag(f) threshold(.5)
assert r(N) == 5
* lev(kitten,sitting)=3, max len 7 -> 3/7
assert abs(d[1] - 3/7) < 1e-6
assert d[2] == 0
assert d[3] == 1
assert d[4] == 0
assert abs(d[5] - 1/6) < 1e-6
assert f[3] == 1 & f[1] == 0 & f[2] == 0
assert r(flagged) == 1

* --- (2) threshold moves the routing count ---------------------------------
llmsieve a b, threshold(.1) noreport
assert r(flagged) == 3

* --- (3) a delta equal to the threshold is not flagged -----------------------
clear
input str10 a str10 b
"abcd" "abce"
end
llmsieve a b, threshold(.25) gendelta(d) genflag(f) noreport
assert d[1] == .25 & f[1] == 0 & r(flagged) == 0

* --- (4) Unicode: an accented letter is one character --------------------------
clear
input str20 a str20 b
"niño" "nino"
end
llmsieve a b, gend(d) genf(f) noreport
assert abs(d[1] - 1/4) < 1e-9

* --- (5) gen() alone is ambiguous between gendelta() and genflag() -------------
capture llmsieve a b, gen(x) noreport
assert _rc == 198

* --- restore the five-row data for the if test --------------------------------
clear
input str20 a str20 b
"kitten"   "sitting"
"transport" "transport"
"abc"      "xyz"
""         ""
"health"   "wealth"
end

* --- (6) if restriction ------------------------------------------------------
llmsieve a b if _n <= 2, noreport
assert r(N) == 2

di as res "ALL TESTS PASSED"
