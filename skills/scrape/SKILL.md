---
name: scrape
description: Scrape any webpage as clean markdown via Bright Data Web Unlocker API. Bypasses bot detection and CAPTCHA. Uses the saved bdata login, or the BRIGHTDATA_API_KEY and BRIGHTDATA_UNLOCKER_ZONE environment variables.
---

# Bright Data - Web Scraper

Scrape any webpage and get clean markdown content using Bright Data's Web Unlocker API. Automatically bypasses bot detection and CAPTCHA.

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
bash scripts/scrape.sh "url"
```

**Parameters:**
- `url` (required): The webpage URL to scrape

**Examples:**
```bash
# Scrape a news article
bash scripts/scrape.sh "https://example.com/article"

# Scrape a product page
bash scripts/scrape.sh "https://shop.example.com/product/123"
```

## Output Format

Returns clean markdown content extracted from the webpage:
```markdown
# Page Title

Main content of the page converted to markdown format...

## Section Heading

More content...
```

## Features

- **Bot Detection Bypass**: Automatically handles anti-bot measures
- **CAPTCHA Solving**: Bypasses CAPTCHA challenges
- **Clean Markdown**: Returns well-formatted markdown content
- **JavaScript Rendering**: Handles JavaScript-heavy pages

## Dependencies

- `curl` - For API requests
- `jq` - For JSON processing
