{smcl}
{* *! version 1.0.3  27dec2026}{...}
{title:Title}

{p2colset 5 24 26 2}{...}
{p2col :{cmd:ai_privacy_gate} {hline 2}}Scan text fields for likely PII before they are sent to a hosted LLM{p_end}
{p2colreset}{...}


{title:Syntax}

{p 8 16 2}
{cmd:ai_privacy_gate} {varlist} {ifin}{cmd:,}
[{opt a:ction(report|mask|stop)} {opt gen:flag(newvar)} {opt norep:ort}]

{p 4 6 2}
{it:varlist} names one or more string variables (case notes, comments,
open-ended responses).


{title:Description}

{pstd}
Text sent from your machine to a hosted language model cannot be recalled,
so find personally identifiable information before the API call.
{cmd:ai_privacy_gate} scans string variables for six likely-PII pattern
classes: Social Security numbers with dashes, 10-digit phone numbers with
separators, email addresses, numeric month/day/year dates with a four-digit
year (slash or dash), a limited street-address pattern, and tagged record numbers ({cmd:MRN:}, {cmd:Case #}).  It reports
flagged-row counts by class.

{pstd}
The command can also stop the run or mask the matches.  With
{cmd:action(stop)} it exits with an error when anything is flagged, so a
data-use agreement's {cmd:"}no identified records leave the building{cmd:"}
clause becomes a line of code that stops the pipeline.  With {cmd:action(mask)} it replaces each match,
in place, with a {cmd:[REDACTED-CLASS]} tag.  It changes the data in
memory, so run it on a copy: {cmd:preserve} first, and {cmd:restore}
brings back the originals.

{pstd}
A pattern scan is a minimum check and cannot find every identifier: free
text can identify a person with no pattern at all ({cmd:"}the only welder in
Marfa{cmd:"}).  The scan finds identifiers that follow a pattern; a person
still has to read the text and judge the rest.


{title:Options}

{phang}
{opt action(report|mask|stop)} sets what happens on a hit.
{cmd:report} (the default) prints counts and returns them.
{cmd:mask} replaces matches with {cmd:[REDACTED-CLASS]} tags in the data
in memory.
{cmd:stop} reports, then exits with error 459 if any row was flagged; this
is the pipeline-gate mode.

{phang}
{opt genflag(newvar)} creates a byte variable marking rows with any hit,
for routing flagged rows to local-only handling.

{phang}
{opt noreport} suppresses the table; results are still returned.


{title:Examples}

{pstd}Scan two note fields and mark flagged rows:{p_end}

{phang2}{cmd:. ai_privacy_gate notes comments, genflag(pii)}{p_end}

{pstd}Gate a pipeline: halt the do-file if any row is flagged:{p_end}

{phang2}{cmd:. ai_privacy_gate notes, action(stop)}{p_end}

{pstd}Mask a copy for export:{p_end}

{phang2}{cmd:. preserve}{p_end}
{phang2}{cmd:. ai_privacy_gate notes, action(mask)}{p_end}
{phang2}{cmd:. ai_privacy_gate notes, action(stop)  // passes only if the mask held}{p_end}
{phang2}{cmd:. restore}{p_end}


{title:Stored results}

{pstd}
{cmd:ai_privacy_gate} stores the following in {cmd:r()}:

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(rows)}}rows flagged by any class{p_end}
{synopt:{cmd:r(total)}}sum of flagged-row counts across classes{p_end}
{synopt:{cmd:r(ssn)}, {cmd:r(phone)}, {cmd:r(email)}, {cmd:r(date)}, {cmd:r(address)}, {cmd:r(idnum)}}flagged rows per class; a row counts once per class, however many variables match{p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(action)}}action taken{p_end}


{title:Author}

{pstd}
Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
