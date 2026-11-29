#!/bin/sh
# Залить store/demo/budget.json в debug-сборку на эмуляторе и перезапустить.
A=~/Library/Android/sdk/platform-tools/adb
P=com.pinchukov.budget
$A shell am force-stop $P
$A push "$(dirname "$0")/budget.json" /data/local/tmp/budget.json >/dev/null
$A shell run-as $P sh -c "'mkdir -p app_flutter/BudgetApp && cp /data/local/tmp/budget.json app_flutter/BudgetApp/budget.json && rm -f app_flutter/BudgetApp/*.bak'"
$A shell am start -n $P/com.pinchukovartur.budget.MainActivity >/dev/null
