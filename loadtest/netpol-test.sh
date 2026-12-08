#!/usr/bin/env bash
# Labelled client must reach the service; unlabelled client must be blocked. Exits non-zero on failure.
set -Eeuo pipefail
NS=inventory; URL=http://inventory-service/health; FAILS=0
run() { kubectl -n $NS run "$1" --rm -i --restart=Never --quiet --image=busybox:1.36 ${2:+--labels=$2} --command -- "${@:3}"; }
echo "== labelled client (retries: a new pod may need a few seconds before the policy admits it)"
ok=no; for i in $(seq 1 6); do run np-ok inventory-client=true wget -q -T 3 -O- $URL >/dev/null 2>&1 && { ok=yes; echo "  reached on attempt $i"; break; }; sleep 3; done
[ $ok = yes ] && echo "  PASS labelled client allowed" || { echo "  FAIL labelled client blocked"; FAILS=$((FAILS+1)); }
echo "== unlabelled client"
run np-no "" wget -q -T 5 -O- $URL >/dev/null 2>&1 && { echo "  FAIL unlabelled client allowed"; FAILS=$((FAILS+1)); } || echo "  PASS unlabelled client blocked"
echo "== RESULT: $([ $FAILS -eq 0 ] && echo PASS || echo FAIL)"; [ $FAILS -eq 0 ]
