{smcl}
{* *! version 1.0.3  27dec2026}{...}
{title:Title}

{p2colset 5 16 18 2}{...}
{p2col :{cmd:loebias} {hline 2}}Level-of-effort sensitivity: does the outcome estimate stop changing as harder-to-reach respondents are added?{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}
{cmd:loebias} {it:outcomevar} {ifin}{cmd:,} {opt att:empts(varname)}
[{opt thres:hold(#)} {opt gr:aph} {opt graphn:ame(name)} {opt norep:ort}]

{title:Description}

{pstd}
The respondents who needed the most calls are the closest available stand-ins
for the people who never answered.  {cmd:loebias} computes the cumulative
estimate of {it:outcomevar} (its mean among respondents reached within {it:k}
attempts, for each {it:k}) as each attempt level is folded in, reports the
last-step change, and calls the series stable when that change is under
{opt threshold()}.
A series that is still drifting suggests that later respondents differ from
earlier ones: treat the full-sample estimate as provisional and pair it with a frame comparison ({helpb nonresponse},
{helpb reachcheck}).

{pstd}
It requires a real contact-attempts variable with at least three levels and
refuses otherwise: arrival order is not effort, and the command does not
accept it as a substitute.  Respondents with a missing outcome or a missing
attempts value are left out.

{title:Options}

{phang}{opt attempts(varname)} is required: the numeric number of contact
attempts for each respondent.{p_end}
{phang}{opt threshold(#)} sets the size of last-step change below which the
series is called stable; default {cmd:0.5}.  The unit is percentage points when
every outcome value lies between 0 and 1, and the outcome's own unit
otherwise.{p_end}
{phang}{opt graph} draws the cumulative estimate against the number of
attempts, in a graph named {cmd:loebias}.{p_end}
{phang}{opt graphname(name)} draws the graph under another name.  A graph in
memory with the same name is replaced.{p_end}
{phang}{opt noreport} suppresses the table.{p_end}

{title:Example}

{phang2}{cmd:. clear}{p_end}
{phang2}{cmd:. set seed 20260704}{p_end}
{phang2}{cmd:. set obs 900}{p_end}
{phang2}{cmd:. generate byte attempts = 1 + floor(3*runiform())}{p_end}
{phang2}{cmd:. generate byte engaged = runiform() < 0.60 - 0.15*(attempts==3)}{p_end}
{phang2}{cmd:. loebias engaged, attempts(attempts) graph}{p_end}

{title:Stored results}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(levels)}, {cmd:r(final)}}effort levels; estimate with every attempt level included{p_end}
{synopt:{cmd:r(last_change)}, {cmd:r(stable)}}last-step change, in the outcome's own unit (a proportion for a 0/1 outcome); 1 if stable, 0 if not{p_end}
{p2col 5 20 24 2: Matrices}{p_end}
{synopt:{cmd:r(table)}}k, N, cumulative estimate{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
