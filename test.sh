#!/usr/bin/env bash
set -euo pipefail

PROXY_URL="http://localhost:3000/"

echo "=== Burst of 8 requests (same client) ==="
echo "Expected: Requests 1-5 -> HTTP 200 alternating ports 4001/4002; Requests 6-8 -> HTTP 429"
for i in $(seq 1 8); do
  printf "Request %d: " "$i"
  curl -s -w " [HTTP %{http_code}]\n" "$PROXY_URL"
done

echo ""
echo "=== Wait 1.2s for 1 token to refill ==="
sleep 1.2
printf "Request 9: "
curl -s -w " [HTTP %{http_code}]\n" "$PROXY_URL"
