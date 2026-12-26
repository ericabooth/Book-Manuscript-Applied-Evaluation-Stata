{smcl}
{* *! version 1.0.2  27dec2026}{...}
{title:Title}

{p2colset 5 20 22 2}{...}
{p2col :{cmd:likertscale} {hline 2}}Row-mean index, Cronbach's alpha, and percent-agree variables for a battery of items{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}
{cmd:likertscale} {varlist} {ifin}{cmd:,}
[{opt ag:ree(numlist)} {opt gens:tub(stub)} {opt ind:ex(newvar)} {opt noal:pha} {opt norep:ort}]

{title:Description}

{pstd}
{cmd:likertscale} computes a row-mean
index across the items, Cronbach's alpha for the battery, and one labeled
0/100 percent-agree variable per item (100 when the answer counts as
agreement, so the variable's mean is the percent who agree; top-two-box by
default, detected from the items' observed range).  The percent-agree
variables are the ones a program audience actually reads.  The report warns when alpha
falls below the 0.70 research floor or above the 0.95 redundancy ceiling.

{pstd}
The items must be numeric and coded in one direction; {cmd:likertscale} does
not encode text answers or reverse-code items.  A respondent who skipped some
items stays in: the index averages the items that respondent answered, and
each percent-agree variable is missing where its item is missing.  Only
respondents who answered none of the items are left out of {cmd:r(N)}.
Alpha comes from {help alpha} without the {cmd:asis} option, so {cmd:alpha}
reverses a negatively correlated item while the index averages it as coded.

{title:Options}

{phang}{opt agree(numlist)} names the response values that count as agreement, as integers of 1 or more; default is the largest value observed in any item and the value one below it.
Name the values for a yes/no battery, where that default counts every answer (a note says so), and wherever the top answer may not occur in the data.{p_end}
{phang}{opt genstub(stub)} prefixes the percent-agree variables; default {cmd:agree}.{p_end}
{phang}{opt index(newvar)} names the row-mean index; default {cmd:scaleindex}.{p_end}
{phang}{opt noalpha} skips the reliability step, which needs at least two items that vary; without them {cmd:alpha} stops the command before any variable is made.{p_end}
{phang}{opt noreport} suppresses the printed summary; the stored results are still left behind.{p_end}

{title:Example}

{pstd}Five items coded 1 to 5, where 4 and 5 are agreement:{p_end}

{phang2}{cmd:. likertscale q1 q2 q3 q4 q5, agree(4 5)}{p_end}

{title:Stored results}

{synoptset 18 tabbed}{...}
{p2col 5 18 22 2: Scalars}{p_end}
{synopt:{cmd:r(N)}, {cmd:r(items)}, {cmd:r(alpha)}}respondents who answered at least one item, item count, reliability (missing with {opt noalpha}){p_end}
{p2col 5 18 22 2: Macros}{p_end}
{synopt:{cmd:r(agree)}, {cmd:r(index)}, {cmd:r(agreevars)}}settings and variables built{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
