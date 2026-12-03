---
name: search
description: Search Google via Bright Data SERP API. Returns structured JSON results with title, link, and description. Uses the saved bdata login, or the BRIGHTDATA_API_KEY and BRIGHTDATA_UNLOCKER_ZONE environment variables.
---

# Bright Data - Google Search

Search Google and get structured JSON results using Bright Data's SERP API.

## Setup

If `bdata login` has been run, there is nothing to set up. The script uses the saved API key and Web Unlocker zone.

To log in with an API key instead of a browser, which also creates and saves the zone:
```bash
bdata login --api-key "your-api-key"
```

Without the Bright Data CLI, set both environment variables. They override the saved login:
```bash
export BRIGHTDATA_API_KEY="your-api-key"
export BRIGHTDATA_UNLOCKER_ZONE="your-zone-name"
```

Get a key from your [Bright Data account settings](https://brightdata.com/cp/setting/users?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata). Create a zone at brightdata.com/cp by clicking "Add" (top-right), selecting "Unlocker zone".

## Usage

```bash
bash scripts/search.sh "query" [cursor]
```

**Parameters:**
- `query` (required): Search term
- `cursor` (optional): Page number for pagination (0-indexed, default: 0)

**Examples:**
```bash
# Basic search
bash scripts/search.sh "climate change"

# Get page 2 of results
bash scripts/search.sh "climate change" 1
```

## Output Format

Returns JSON with structured `organic` array:
```json
{
  "organic": [
    {
      "link": "https://example.com/article",
      "title": "Article Title",
      "description": "Brief description of the page..."
    }
  ]
}
```

## Dependencies

- `curl` - For API requests
- `jq` - For JSON processing
