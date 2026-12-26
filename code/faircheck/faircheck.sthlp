{smcl}
{* *! version 1.0.2  27dec2026}{...}
{title:Title}

{p2colset 5 18 20 2}{...}
{p2col :{cmd:faircheck} {hline 2}}Group-wise error audit of a binary prediction{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}
{cmd:faircheck} {it:truthvar} {it:predvar} {ifin}{cmd:,} {opt by(groupvar)} [{opt rat:io(#)} {opt norep:ort}]

{title:Description}

{pstd}
A prediction that is accurate on average can still have different error
rates in different groups.  {cmd:faircheck} tabulates, for each group of
{opt by()}: N, the base rate (the share who truly qualify), the selection
rate (the share the prediction selects), the true-positive rate (of the
people who truly qualify, the share the prediction selects), the
false-positive rate (of those who do not, the share it selects), and
precision (of those it selects, the share who truly qualify).  It
then reports the selection-rate parity ratio (the lowest group's selection
rate over the highest group's, the four-fifths screen) and the largest
cross-group gaps in TPR and FPR.  Both variables must be 0/1.  TPR is undefined
(missing) in a group where nobody truly qualifies, and FPR where everybody
does; a gap is missing unless at least two groups have the rate.  The end of
the output states a result that matters in any audit: when base rates differ across groups, a prediction
that is not perfectly accurate cannot have equal TPR, equal FPR, and equal precision
in every group at once, so the choice of which error to equalize is a policy
decision to make openly.

{title:Options}

{phang}{opt by(groupvar)} names the numeric group variable; it is required.
Value labels, if any, name the rows.{p_end}
{phang}{opt ratio(#)} sets the threshold for the parity ratio; default {cmd:0.8},
the four-fifths screen.{p_end}
{phang}{opt noreport} suppresses the table; results are still returned.{p_end}

{title:Example}

{phang2}{cmd:. faircheck need select, by(groupB)}{p_end}

{title:Stored results}

{synoptset 18 tabbed}{...}
{p2col 5 18 22 2: Scalars}{p_end}
{synopt:{cmd:r(N)}, {cmd:r(groups)}}sample and group count{p_end}
{synopt:{cmd:r(tpr_gap)}, {cmd:r(fpr_gap)}}largest cross-group gaps, or missing{p_end}
{synopt:{cmd:r(parity_ratio)}}lowest over highest selection rate; missing if no row is selected{p_end}
{synopt:{cmd:r(parity_flag)}}1 if the parity ratio is below {opt ratio()}, 0 if not, missing if undefined{p_end}
{p2col 5 18 22 2: Matrices}{p_end}
{synopt:{cmd:r(table)}}N, base rate, selection rate, TPR, FPR, and precision, one row per group{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
