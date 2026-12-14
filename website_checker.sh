#!/usr/bin/env bash
#
# website_checker.sh - report whether one or more websites are up.
#
# Usage:
#   ./website_checker.sh <url> [url ...]
#   ./website_checker.sh https://example.com https://github.com
#
# Exit codes:
#   0  every site answered 2xx/3xx
#   1  at least one site was down or unreachable
#   2  bad usage
#
# Results are appended to website_status.log next to this script.

set -uo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
LOG_FILE="$SCRIPT_DIR/website_status.log"

usage() {
    echo "Usage: $(basename "$0") <website_url> [more_urls...]"
    exit 2
}

check_website() {
    local url=$1

    # -L follows redirects, -s silences progress, -o /dev/null drops the body,
    # --max-time keeps a dead host from hanging the run.
    local response
    response=$(curl -L -s -o /dev/null --max-time 20 \
        -w "%{http_code} %{time_total}" "$url" 2>/dev/null)

    local status_code response_time
    status_code=$(echo "$response" | awk '{print $1}')
    response_time=$(echo "$response" | awk '{print $2}')

    # 000 means curl never got a response (DNS failure, timeout, refused).
    if [ -z "$status_code" ] || [ "$status_code" = "000" ]; then
        echo "$(date): $url is UNREACHABLE" | tee -a "$LOG_FILE"
        return 1
    fi

    if [ "$status_code" -ge 200 ] && [ "$status_code" -lt 400 ]; then
        echo "$(date): $url is UP. Status: $status_code. Response time: ${response_time}s" | tee -a "$LOG_FILE"
        return 0
    fi

    echo "$(date): $url is DOWN. Status code: $status_code" | tee -a "$LOG_FILE"
    return 1
}

if [ "$#" -eq 0 ]; then
    usage
fi

failures=0
for url in "$@"; do
    check_website "$url" || failures=$((failures + 1))
done

if [ "$failures" -gt 0 ]; then
    echo "$failures of $# site(s) had problems. Log: $LOG_FILE"
    exit 1
fi

echo "All $# site(s) are reachable. Log: $LOG_FILE"
exit 0
