#!/bin/bash
# ----------------------------------------------------------------------------
# Validation script 0194: 23_ch_08
# Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 159 (Chapter 5)
# The cron line and the schtasks command that run ch05_monitoring.do every
# weekday morning, and the three claims printed after them:
#   - the batch log lands in the folder the job starts in;
#   - started from any folder other than code/, the run stops with r(199);
#   - batch mode returns exit status 0 even when the do-file stops on an error.
# The cron command runs for real, with ~/eval standing for a copy of code/
# and /usr/local/bin/stata-se replaced by $STATA. The schtasks command cannot
# run on macOS or Linux, so its syntax is checked against the schtasks
# documentation instead.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
set -u
fail() { echo "VALIDATION FAILED: $*"; exit 1; }
: "${BOOKROOT:?set BOOKROOT to the book repository folder}"
: "${STATA:?set STATA to your Stata executable}"
TEX="$BOOKROOT/LaTeXBookCode/src/chapters/23_ch05.tex"
WORK="$(pwd)"

# The printed block, read from the book
# (carriage returns removed, in case Git checked the book out with Windows line ends)
block="$(tr -d '\r' < "$TEX" | awk '/^# crontab -e/{p=1} p{print} p&&/\/st 07:00/{exit}')"
[ -n "$block" ] || fail "the cron block was not found in the book"
echo "$block"
cronline="$(echo "$block" | grep '^0 7 ')"
[ -n "$cronline" ] || fail "no cron line in the block"

# 1. The cron line: one line, five schedule fields, weekdays at 7:00
read -r f_min f_hour f_dom f_mon f_dow cmd <<< "$cronline"
[ "$f_min $f_hour $f_dom $f_mon $f_dow" = "0 7 * * 1-5" ] \
    || fail "cron schedule fields are '$f_min $f_hour $f_dom $f_mon $f_dow'"
case "$cmd" in *\\) fail "the cron command ends in a line continuation" ;; esac
echo "cron schedule: minute 0, hour 7, Monday (1) to Friday (5)"

# 2. Run the cron command as printed, from a copy of code/ standing for ~/eval
mkdir -p "$WORK/eval"
cp -R "$BOOKROOT/code/." "$WORK/eval/"
rm -f "$WORK/eval/ch05_monitoring.log"
# an empty profile.do in each folder Stata starts in, as the runner gives every script
: > "$WORK/eval/profile.do"
run="${cmd/\/usr\/local\/bin\/stata-se/\"$STATA\"}"
[ "$run" != "$cmd" ] || fail "the cron command does not call /usr/local/bin/stata-se"
echo "running: $run"
(cd "$WORK" && HOME="$WORK" bash -c "$run")
status=$?
log="$WORK/eval/ch05_monitoring.log"
[ "$status" -eq 0 ] || fail "the cron command returned exit status $status"
[ -f "$log" ] || fail "no ch05_monitoring.log in the folder the job changed into"
tr -d '\r' < "$log" | grep -q '^DONE$' || fail "the run did not reach DONE; see $log"
if tr -d '\r' < "$log" | grep -qE '^r\([0-9]+\);'; then fail "the run stopped on an error"; fi
echo "the cron run finished, and its log is in the folder the job started in"

# 3. Started from another folder, the log lands there and the run stops with
#    r(199), while batch mode still returns exit status 0
mkdir -p "$WORK/elsewhere"
: > "$WORK/elsewhere/profile.do"
# a relative path, since batch mode splits a do-file path at its first space
(cd "$WORK/elsewhere" && HOME="$WORK" "$STATA" -b do ../eval/ch05_monitoring.do)
status=$?
log2="$WORK/elsewhere/ch05_monitoring.log"
[ -f "$log2" ] || fail "no log in the folder the job started in"
tr -d '\r' < "$log2" | grep -qE '^r\(199\);' || fail "the run from another folder did not stop with r(199)"
tr -d '\r' < "$log2" | grep -q '^DONE$' && fail "the run from another folder reached DONE"
first="$(tr -d '\r' < "$log2" | grep -m1 'is unrecognized$')"
# the text: the run stops at the first of the code/ subfolder commands the do-file calls
# the commands the do-file adds with adopath ++ "`c(pwd)'/NAME", and the first line that calls one
names="$(sed -nE 's/^adopath \+\+ "`c\(pwd\)'"'"'\/([a-z_]+)".*/\1/p' "$BOOKROOT/code/ch05_monitoring.do" | paste -sd'|' -)"
[ -n "$names" ] || fail "no adopath ++ lines for code/ subfolders in ch05_monitoring.do"
want="$(grep -m1 -oE "^[[:space:]]*($names)([[:space:]]|,|$)" "$BOOKROOT/code/ch05_monitoring.do" | tr -d '[:space:],')"
[ -n "$want" ] || fail "no call to a code/ subfolder command in ch05_monitoring.do"
[ "$first" = "command $want is unrecognized" ] \
    || fail "the first failure was '$first', not $want, the first code/ command the do-file calls"
echo "from another folder: $first, r(199)"
[ "$status" -eq 0 ] || fail "batch mode returned exit status $status after the error; the book says 0"
echo "batch mode returned exit status 0 although the do-file stopped with r(199)"

# 4. The schtasks command: the documented options, joined across ^ lines
sch="$(echo "$block" | awk '/^schtasks/{p=1} p{print}')"
echo "$sch" | sed '$d' | grep -qv ' \^$' && fail "a schtasks line before the last does not end in ' ^'"
joined="$(echo "$sch" | sed 's/ \^$//' | tr '\n' ' ' | tr -s ' ')"
echo "joined: $joined"
for opt in '/create' '/tn "SurveyMonitor"' \
           '/tr "StataSE-64.exe /e do C:\eval\ch05_monitoring.do"' \
           '/sc weekly' '/d MON,TUE,WED,THU,FRI' '/st 07:00'; do
    case "$joined" in *"$opt"*) ;; *) fail "schtasks is missing $opt" ;; esac
done
# /d with /sc weekly takes MON..SUN; /st takes HH:mm; /tr may be at most 261 characters
tr_arg="StataSE-64.exe /e do C:\eval\ch05_monitoring.do"
[ "${#tr_arg}" -le 261 ] || fail "/tr is longer than 261 characters"
echo "schtasks: /sc weekly with /d MON-FRI and /st 07:00 is the documented weekday form"

echo "VALIDATION PASSED: 23_ch_08"
