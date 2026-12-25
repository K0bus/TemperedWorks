#!/usr/bin/env bash
# Offline checks for TemperedWorks. Run from anywhere: bash tests/run.sh
# 1) luajit syntax check of every addon .lua  2) fake-WoW-API tests (enUS + frFR)
cd "$(dirname "$0")/.." || exit 1
export CW_ROOT="$PWD"
fail=0
while IFS= read -r f; do
  luajit -bl "$f" >/dev/null 2>/tmp/cw_syntax.err || { echo "SYNTAX FAIL $f"; cat /tmp/cw_syntax.err; fail=1; }
done < <(find TemperedWorks -name '*.lua')
cd tests
for t in test_calc test_profguide test_autoroute test_data test_diff test_price2 test_v3 test_art test_modules test_loc test_classtrainer test_learning test_nav test_apiscan test_fishing test_classguides test_classguide test_dungeons test_gear_parts test_journal_parts test_journal_ui_parts; do
  for loc in enUS frFR; do
    out=$(LOC=$loc luajit $t.lua 2>&1) && echo "ok   $t [$loc]" || { echo "FAIL $t [$loc]"; echo "$out" | tail -8; fail=1; }
  done
done
python3 -I check_loc.py || fail=1
python3 -I test_build_journal.py || fail=1
python3 -I ../TemperedWorks/Tools/gen_api_list.py --check || fail=1
if command -v node >/dev/null; then (cd ../extension && node test.js) || fail=1; fi
exit $fail
