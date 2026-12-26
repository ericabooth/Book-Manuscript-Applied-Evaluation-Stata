{smcl}
{* *! version 1.0.1  27dec2026}{...}
{title:Title}

{p2colset 5 20 22 2}{...}
{p2col :{cmd:nonresponse} {hline 2}}Frame-vs-respondent diagnosis, response model, and raking weights{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}
{cmd:nonresponse} {it:respvar} {ifin}{cmd:,} {opt fr:ame(varlist)}
[{opt gen:erate(newvar)} {opt tol:erance(#)} {opt iter:ate(#)} {opt nomod:el} {opt norep:ort}]

{p 4 6 2}
Run on the sampling frame with {it:respvar} = 1 for responders, 0 otherwise;
{opt frame()} names the categorical variables whose frame values you trust.

{title:Description}

{pstd}
A response rate cannot show whether the people who answered differ from the
frame they were drawn from; {cmd:nonresponse} checks that.  It tabulates
respondent versus frame shares for every category of every {opt frame()}
variable, fits the response model (a logit of responding on the frame
variables, with the output displayed), and with {opt generate()} rakes the
responding cases to the frame margins by iterative proportional fitting.
The weights are normalized to mean 1, and the command stops if raking does
not converge.

{pstd}
It stops with an error instead of guessing: a category with zero responders
cannot be raked back into the sample (error 459), and non-convergence is an
error, not a warning.  Always report your main estimates both weighted and
unweighted.

{pstd}
Rows with a missing {it:respvar} or a missing {opt frame()} value are left out
of every count, including the response rate, and a note gives their number.

{title:Options}

{phang}{opt frame(varlist)} is required: numeric categorical variables with no
more than 20 categories each and no negative or fractional codes, which the
logit does not accept.{p_end}
{phang}{opt generate(newvar)} creates the raking weight, which is missing for
nonresponders.{p_end}
{phang}{opt tolerance(#)} sets the convergence rule for raking: it stops when
no adjustment in a full pass differs from 1 by as much as {it:#}; default
{cmd:0.0005}.{p_end}
{phang}{opt iterate(#)} sets the largest number of passes; default {cmd:50}.
Without convergence the command stops with error 430 and creates no weight.{p_end}
{phang}{opt nomodel} skips the response model.{p_end}
{phang}{opt noreport} suppresses the table of gaps but not the response model;
add {opt nomodel} for no output.{p_end}

{title:Example}

{phang2}{cmd:. sysuse nlsw88, clear}{p_end}
{phang2}{cmd:. set seed 20260704}{p_end}
{phang2}{cmd:. generate byte resp = runiform() < cond(race == 1, .5, .3)}{p_end}
{phang2}{cmd:. nonresponse resp, frame(race collgrad) generate(w)}{p_end}

{title:Stored results}

{synoptset 18 tabbed}{...}
{p2col 5 18 22 2: Scalars}{p_end}
{synopt:{cmd:r(N_frame)}, {cmd:r(N_resp)}}frame and responder counts{p_end}
{synopt:{cmd:r(maxgap)}}largest signed gap, pp{p_end}
{synopt:{cmd:r(iters)}, {cmd:r(wmin)}, {cmd:r(wmax)}}raking passes and weight range (with {opt generate()}){p_end}
{p2col 5 18 22 2: Matrices}{p_end}
{synopt:{cmd:r(table)}}respondent %, frame %, gap by category{p_end}

{pstd}Unless {opt nomodel} is specified, the results of {helpb logit} are left in
{cmd:e()}.{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
