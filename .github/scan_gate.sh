set -euo pipefail
Q="--repository-name rp-nutrition-app --image-id imageTag=$1"

# Perl CVEs with no Debian fix yet; the app does not use Perl
ALLOWED="CVE-2026-151128 CVE-2026-151129"
REVIEW_BY="2027-01-27"
[[ $(date +%F) > $REVIEW_BY ]] && ALLOWED=""

STATUS=PENDING
for i in $(seq 1 30); do
  STATUS=$(aws ecr describe-image-scan-findings $Q --query imageScanStatus.status --output text 2>/dev/null || echo PENDING)
  [ "$STATUS" = "COMPLETE" ] && break
  sleep 10
done
[ "$STATUS" = "COMPLETE" ] || { echo "Scan not complete: $STATUS"; exit 1; }

FOUND=$(aws ecr describe-image-scan-findings $Q --query "imageScanFindings.findings[?severity=='CRITICAL'].name" --output text)
BLOCKED=0
for cve in $FOUND; do
  case " $ALLOWED " in
    *" $cve "*) echo "Excepted: $cve" ;;
    *) echo "Blocked: $cve"; BLOCKED=1 ;;
  esac
done
exit $BLOCKED
