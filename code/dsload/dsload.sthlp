{smcl}
{title:Title}
{p}{cmd:dsload} -- load project controls, verify{p_end}
{title:Syntax}
{p}{cmd:dsload using} {it:datafile}{cmd:,}
     [{cmdab:c:ontrols(}{it:file}{cmd:)} {cmdab:v:erify}]{p_end}
{title:Description}
{p}{cmd:dsload} loads a dataset after running a
 project controls file and confirming its path.{p_end}
{title:Example}
{p}{cmd:. sysuse auto, clear}{p_end}
{p}{cmd:. save data.dta, replace}{p_end}
{p}{cmd:. dsload using data.dta, verify}{p_end}
