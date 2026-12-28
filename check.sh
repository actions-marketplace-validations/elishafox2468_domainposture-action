#!/usr/bin/env bash
# DomainPosture GitHub Action: checks SPF/DKIM/DMARC via the free public API.
set -uo pipefail
API="https://domainposture.domainposture-hq.workers.dev/api/public/check"
SITE="https://domainposture.domainposture-hq.workers.dev"
rank() { case "$1" in A*) echo 5;; B*) echo 4;; C*) echo 3;; D*) echo 2;; F*) echo 1;; *) echo 0;; esac; }
min=$(rank "${DP_MIN_GRADE:-B}")
report="| Domain | Grade | Score | SPF | DMARC | Report |\n|---|---|---|---|---|---|"
fail=0; lowest="A"; lowest_rank=5
for d in $(echo "${DP_DOMAINS}" | tr ',\n' '  '); do
  d=$(echo "$d" | tr -d '[:space:]'); [ -z "$d" ] && continue
  q="domain=$d"; [ -n "${DP_SELECTOR:-}" ] && q="$q&selector=${DP_SELECTOR}"
  json=$(curl -fsS --max-time 30 "$API?$q") || { echo "::error::Could not check $d"; fail=1; continue; }
  grade=$(echo "$json" | jq -r '.grade // "?"'); score=$(echo "$json" | jq -r '.score // "?"')
  spf=$(echo "$json" | jq -r '.spf.status // "?"'); dmarc=$(echo "$json" | jq -r '.dmarc.status // "?"')
  r=$(rank "$grade")
  [ "$r" -lt "$lowest_rank" ] && { lowest_rank=$r; lowest=$grade; }
  report="$report\n| $d | $grade | $score | $spf | $dmarc | [details]($SITE/check/$d) |"
  if [ "$r" -lt "$min" ]; then echo "::error title=DomainPosture::$d scored $grade ($score/100), below ${DP_MIN_GRADE}. Fix guide: $SITE/check/$d"; fail=1
  else echo "::notice title=DomainPosture::$d scored $grade ($score/100)"; fi
  echo "$json" | jq -r '[.spf.issues[]?, .dmarc.issues[]?, .dkim.issues[]?] | .[] | "::warning title='"$d"'::\(.)"' 2>/dev/null || true
done
report="$report\n\nWant alerts when a record changes between CI runs? Daily monitoring: $SITE/pricing"
printf "%b\n" "$report" >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"
{ echo "report<<DPEOF"; printf "%b\n" "$report"; echo "DPEOF"; echo "lowest-grade=$lowest"; } >> "${GITHUB_OUTPUT:-/dev/null}"
exit $fail
