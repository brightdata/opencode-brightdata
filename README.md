# opencode-brightdata

[![npm version](https://img.shields.io/npm/v/@brightdata/opencode-brightdata?style=flat-square)](https://www.npmjs.com/package/@brightdata/opencode-brightdata)
[![npm downloads](https://img.shields.io/npm/dw/@brightdata/opencode-brightdata?style=flat-square)](https://www.npmjs.com/package/@brightdata/opencode-brightdata)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](https://github.com/brightdata/opencode-brightdata/blob/main/LICENSE)
[![Powered by Bright Data](https://img.shields.io/badge/Powered%20by-Bright%20Data-3D7FFC?style=flat-square)](https://brightdata.com/?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata)

OpenCode plugin for [Bright Data](https://brightdata.com/?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata) — gives your AI agent reliable web scraping, search, and structured data from 1,200+ sites via the [Bright Data CLI](https://github.com/brightdata/cli).

**Free tier: 5,000 requests/month** across all commands - search, scrape, pipelines, and more. No credit card required.

## Installation

The plugin works with OpenCode 2 and with OpenCode 1.4 or later.

**OpenCode 2**

```bash
opencode plugin add @brightdata/opencode-brightdata@latest
```

The `@latest` tag keeps the plugin up to date: OpenCode checks for a new version on startup and every 24 hours and installs it. Without a tag, OpenCode stays on the version you first installed.

Or add it to your `opencode.json` (or global `~/.config/opencode/opencode.json`):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": ["@brightdata/opencode-brightdata@latest"]
}
```

**OpenCode 1.x**

```bash
# Adds the plugin to this project; add -g to install it for every project
opencode plugin @brightdata/opencode-brightdata
```

Or add it to your `opencode.json`. OpenCode 1 uses the `plugin` key instead of `plugins`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "plugin": ["@brightdata/opencode-brightdata"]
}
```

Then install the Bright Data CLI:

```bash
# macOS / Linux
curl -fsSL https://cli.brightdata.com/install.sh | bash

# Or via npm (any platform, requires Node.js 20+)
npm install -g @brightdata/cli
```

## Authentication

On first use, the agent will prompt you to authenticate. You can also set up in advance:

```bash
# Browser login (recommended)
bdata login

# SSH or headless machine: sign in with a device code instead
bdata login --device

# CI or other non-interactive setup: sign in with an API key
bdata login --api-key your-api-key
```

Every option saves your credentials and creates the zones the CLI needs, so all skills work after one login.

To use environment variables instead of a saved login, set an API key and a Web Unlocker zone. The API key alone doesn't select a zone, so search and scraping fail without one:

```bash
export BRIGHTDATA_API_KEY=your-api-key
export BRIGHTDATA_UNLOCKER_ZONE=your-zone-name
```

Get an API key in your [Bright Data account settings](https://brightdata.com/cp/setting/users?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata).

If any of these variables are set in your environment, the plugin passes them to shell commands, so the CLI and skill scripts can use them:

| Variable | Purpose |
| --- | --- |
| `BRIGHTDATA_API_KEY` | API key. Overrides the one saved by `bdata login` |
| `BRIGHTDATA_UNLOCKER_ZONE` | Web Unlocker zone for scraping, and for search when no SERP API zone is set |
| `BRIGHTDATA_SERP_ZONE` | SERP API zone for search |
| `BRIGHTDATA_POLLING_TIMEOUT` | How long to wait for async jobs, in seconds (default 600) |

## What it does

This plugin registers Bright Data skills with OpenCode. Once installed, the agent can:

- **Search** Google, Bing, and Yandex with structured JSON results
- **Scrape** any webpage to clean markdown, HTML, JSON, or screenshots — with automatic bot bypass and CAPTCHA solving
- **Pipelines** — run any of 1,300+ pre-built scrapers for 1,200+ sites, including Amazon, LinkedIn, Instagram, TikTok, YouTube, and Reddit
- **Build scrapers** — guided 6-phase workflow for creating production-ready scrapers
- **MCP integration** — guidance for the Bright Data MCP server's 30 tools: search, page fetching, pre-built scrapers, company and people search, and browser automation
- **Design mirroring** — replicate any website's visual design system
- **Best practices** — auto-loaded API reference when writing Bright Data code
- **Python SDK** — guidance for the `brightdata-sdk` package

## Links

- [Bright Data CLI Documentation](https://docs.brightdata.com/products/cli/overview)
- [Bright Data CLI GitHub](https://github.com/brightdata/cli)
- [OpenCode Plugin Docs](https://opencode.ai/docs/plugins)

## License

MIT
