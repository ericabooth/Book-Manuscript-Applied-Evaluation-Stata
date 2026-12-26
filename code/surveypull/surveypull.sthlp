{smcl}
{* *! version 1.0.3  27dec2026}{...}
{title:Title}

{p2colset 5 19 21 2}{...}
{p2col :{cmd:surveypull} {hline 2}}Platform-aware survey downloads built on {helpb webapi}{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}{cmd:surveypull redcap ,} {opt url(string)} {opt tok:en(string)} [{opt con:tent(string)} {opt clear} {opt sav:ing(filename)} {opt replace} {opt dry:run}]

{p 8 16 2}{cmd:surveypull qualtrics ,} {opt data:center(id)} {opt tok:en(string)} {opt sur:vey(id)} [{cmd:dryrun}]

{title:Description}

{pstd}
Each survey platform has its own API conventions for exporting responses,
and {cmd:surveypull} encodes them so your do-file does not have to.  For REDCap
it builds and (unless {cmd:dryrun}) executes the single tokened POST, through
{helpb webapi}, and loads the records it returns.  For Qualtrics, whose
export is a request, a poll, and a download that ends in a zip file
that Stata cannot yet read directly, {cmd:surveypull} prints the exact
calls, ready to run or to paste into a shell script; this version is dry-run
only for Qualtrics and prints a note saying so.

{pstd}
{cmd:dryrun} prints the call without sending anything.  The printed call
includes the token as you typed it, so run {cmd:dryrun} with a placeholder
such as {cmd:token(YOURTOKEN)}, or close any log you plan to share first.

{pstd}
The other {cmd:redcap} options are: {opt content()}, the kind of REDCap export
(the default is {cmd:record}); {opt clear}, which lets the records replace the
data in memory; and {opt saving()}, which saves the records as a Stata dataset
({opt replace} overwrites an existing file; without it the command stops before
the request is sent).  Without {opt clear}, data in memory stop the command.

{title:Examples}

{phang2}{cmd:. surveypull redcap, url(https://redcap.youruni.edu/api/) token(YOURTOKEN) dryrun}{p_end}
{phang2}{cmd:. surveypull qualtrics, datacenter(ca1) token(YOURTOKEN) survey(SV_abc123)}{p_end}

{title:Stored results}

{synoptset 14 tabbed}{...}
{p2col 5 14 18 2: Scalars}{p_end}
{synopt:{cmd:r(N)}}records loaded from REDCap (not with {cmd:dryrun}){p_end}
{p2col 5 14 18 2: Macros}{p_end}
{synopt:{cmd:r(cmd)}}the REDCap call built, token included{p_end}
{synopt:{cmd:r(save)}}the {cmd:save} line that {opt saving()} adds{p_end}
{synopt:{cmd:r(cmd1)}-{cmd:r(cmd3)}}the Qualtrics calls built, token included{p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
