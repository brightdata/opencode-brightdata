#!/bin/bash
# Capture a screenshot of any URL via Bright Data Web Unlocker
# Usage: bash screenshot.sh "https://target-site.com" "/tmp/output.png"

URL="$1"
OUTPUT="${2:-/tmp/target_screenshot.png}"

if [ -z "$URL" ]; then
    echo "Usage: $0 \"url\" [output_path]" >&2
    exit 1
fi

. "$(dirname "${BASH_SOURCE[0]}")/auth.sh"
bd_require_api_key
bd_require_unlocker_zone

echo "Capturing screenshot of: $URL" >&2

curl -s -X POST 'https://api.brightdata.com/request' \
    -H "Authorization: Bearer $BRIGHTDATA_API_KEY" \
    -H 'Content-Type: application/json' \
    -d "{\"zone\":\"$BRIGHTDATA_UNLOCKER_ZONE\",\"url\":\"$URL\",\"format\":\"raw\",\"data_format\":\"screenshot\"}" \
    --output "$OUTPUT"

if [ $? -eq 0 ] && [ -s "$OUTPUT" ]; then
    echo "Screenshot saved to: $OUTPUT" >&2
    echo "$OUTPUT"
else
    echo "Error: Failed to capture screenshot" >&2
    exit 1
fi
