{smcl}
{* *! version 1.0.3  27dec2026}{...}
{title:Title}

{p2colset 5 22 24 2}{...}
{p2col :{cmd:surveytracker} {hline 2}}Launch-day metadata snapshot, appended to a running instrument tracker{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}
{cmd:surveytracker} {cmd:using} {it:trackerfile}{cmd:,} {opt wave(text)} [{opt var:list(varlist)}]

{title:Description}

{pstd}
Platforms let an editor reword a question mid-field, and the wording your
December respondents saw is recoverable only if the launch pull saved it.
{cmd:surveytracker} snapshots the metadata of the data in memory (variable
names, variable labels, value-label names and text, types, formats) as one
block of rows tagged {opt wave()}, appended to {it:trackerfile} (created on
first use; {cmd:.dta} is added to a name without an extension).  The value-label
text is the whole label definition, so an answer option that nobody has chosen
yet is logged.  A dataset that is not a tracker is refused (error 198).
{opt varlist()} limits the snapshot to the variables named.

{pstd}
To compare the waves, export the tracker to a CSV file and give it to
{helpb cxchangelog} (from SSC), as in the example.

{pstd}
A snapshot is a fixed record, so re-logging an existing wave is refused
(error 110), with no override.  Removing a wave's rows is a deliberate,
visible act on the tracker file itself.

{title:Example}

{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. surveytracker using tracker, wave(2026w1)}{p_end}
{phang2}{cmd:. label variable mpg "Mileage, EPA revised"}{p_end}
{phang2}{cmd:. surveytracker using tracker, wave(2026w2)}{p_end}
{phang2}{cmd:. use tracker, clear}{p_end}
{phang2}{cmd:. export delimited using tracker.csv, replace}{p_end}
{phang2}{cmd:. cxchangelog using tracker.csv, wave(wave) concept(varname) wording(varlab) options(vallabtext) summary}{p_end}

{title:Stored results}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(vars)}}variables logged{p_end}
{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(wave)}}wave tag{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
