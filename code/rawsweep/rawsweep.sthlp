{smcl}
{* *! version 1.0.3  27dec2026}{...}
{title:Title}

{p2colset 5 17 19 2}{...}
{p2col :{cmd:rawsweep} {hline 2}}Manifest of an intake folder, with a PII flag per file{p_end}
{p2colreset}{...}

{title:Syntax}

{p 8 16 2}{cmd:rawsweep ,} {opt dir:ectory(path)} [{opt pat:terns(string)} {cmd:pii} {opt sam:ple(#)} {opt sav:ing(filename)} {cmd:replace} {cmd:clear}]

{title:Description}

{pstd}
Run {cmd:rawsweep} on a shared intake folder before any do-file imports its
files.  It builds a one-row-per-file manifest
(name, extension, bytes), calls out zero-byte files (usually downloads that
failed but reported success), and with {cmd:pii} scans each file's first
{opt sample(#)} rows (default 25) against the same six likely-PII pattern
classes as {helpb ai_privacy_gate}, so protected fields are found at intake.  It reads the files and changes none of them.
Files in subfolders are not listed.

{title:Options}

{phang}{opt directory(path)} is required: the intake folder.{p_end}
{phang}{opt patterns(string)} lists the file names to include, separated by blanks; default
{cmd:*.csv *.txt}.  Upper- and lowercase letters match, so {cmd:ROSTER.CSV} is
included.{p_end}
{phang}{cmd:pii} scans the start of each file for the pattern classes.{p_end}
{phang}{opt sample(#)} sets how many lines of each file to scan, header line
included; default {cmd:25}.{p_end}
{phang}{opt saving(filename)} also writes the manifest as a CSV file, with {cmd:.csv} added
to a name without an extension.  The file may not be one of the intake files, unless it is
an earlier manifest.{p_end}
{phang}{cmd:replace} lets {opt saving()} overwrite an existing file.{p_end}
{phang}{cmd:clear} is required when data are in memory, because the manifest
becomes the dataset in memory.  If no file matches, or the command stops with an
error, your data stay.{p_end}

{title:Example}

{phang2}{cmd:. rawsweep, directory("raw/intake") pii saving("raw/manifest.csv") replace clear}{p_end}

{title:Stored results}

{synoptset 16 tabbed}{...}
{p2col 5 16 20 2: Scalars}{p_end}
{synopt:{cmd:r(files)}, {cmd:r(flagged)}}files found; files with PII hits (0 without {cmd:pii}){p_end}

{title:Author}

{pstd}Eric A. Booth.  Companion tool to {it:Applied Program Evaluation Using Stata}.{p_end}
