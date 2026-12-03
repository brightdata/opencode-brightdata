#!/bin/bash
# Bright Data Google Search (parsed_light JSON)

QUERY="$1"
CURSOR="${2:-0}"

if [ -z "$QUERY" ]; then
    echo "Usage: $0 \"query\" [cursor]" >&2
    exit 1
fi

. "$(dirname "${BASH_SOURCE[0]}")/auth.sh"
bd_require_api_key
bd_require_unlocker_zone

# Build Google search URL with pagination
START=$((CURSOR * 10))
ENCODED_QUERY=$(printf '%s' "$QUERY" | jq -sRr @uri)
SEARCH_URL="https://www.google.com/search?q=${ENCODED_QUERY}&start=${START}"

# Call Bright Data API
PAYLOAD=$(jq -n \
    --arg url "$SEARCH_URL" \
    --arg zone "$BRIGHTDATA_UNLOCKER_ZONE" \
    '{
        url: $url,
        zone: $zone,
        format: "raw",
        data_format: "parsed_light"
    }')

RESPONSE=$(curl -s -X POST 'https://api.brightdata.com/request' \
    -H "Authorization: Bearer $BRIGHTDATA_API_KEY" \
    -H 'Content-Type: application/json' \
    -d "$PAYLOAD")

# Extract and clean organic results
echo "$RESPONSE" | jq '{
    organic: [.organic[]? | select(.link and .title) | {
        link: .link,
        title: .title,
        description: (.description // "")
    }]
}'
