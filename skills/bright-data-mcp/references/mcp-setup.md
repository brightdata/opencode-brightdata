# Bright Data MCP Server Setup

Show the user these steps and let them run them. Do not edit their MCP configuration yourself.

## Prerequisites

A Bright Data account. Every account gets 5,000 free requests a month. For token-based setups, get an API key from your [Bright Data account settings](https://brightdata.com/cp/setting/users?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata).

## Hosted server (recommended)

No install. The server is at:

```
https://mcp.brightdata.com/mcp
```

It accepts two kinds of sign-in, with the same tools and the same account credits:

- **Browser sign-in (OAuth):** the client opens a Bright Data sign-in page and no key is stored in a config file. Use this whenever the client supports it.
- **Token in the URL:** `https://mcp.brightdata.com/mcp?token=<YOUR_API_KEY>`, for clients without OAuth support and for scripts you control.

### OpenCode

```bash
# Add the hosted server (OpenCode 2 saves it in this project's opencode.json; add --global for every project)
opencode mcp add brightdata --url https://mcp.brightdata.com/mcp

# Sign in with your Bright Data account in the browser
opencode mcp auth brightdata

# Check the connection
opencode mcp list
```

Both commands work in OpenCode 1 and OpenCode 2. Inside OpenCode, `/mcps` shows the same list.

### Claude Code

```bash
claude mcp add --transport http brightdata "https://mcp.brightdata.com/mcp?token=<YOUR_API_KEY>"
```

### Cursor and other JSON-configured clients

```json
{
  "mcpServers": {
    "brightdata": {
      "url": "https://mcp.brightdata.com/mcp?token=<YOUR_API_KEY>"
    }
  }
}
```

The top-level key depends on the client. VS Code's `.vscode/mcp.json`, for example, uses `servers`.

## Local server

Runs on the user's machine over stdio with `npx @brightdata/mcp`. It needs Node.js and an `API_TOKEN`.

```json
{
  "mcpServers": {
    "brightdata": {
      "command": "npx",
      "args": ["@brightdata/mcp"],
      "env": {
        "API_TOKEN": "<YOUR_API_KEY>"
      }
    }
  }
}
```

Local-only settings:

| Variable | Default | Purpose |
|----------|---------|---------|
| `API_TOKEN` | none | Required |
| `RATE_LIMIT` | unlimited | For example `100/1h` or `50/30m` |
| `SERP_ZONE` | `mcp_serp` | SERP zone for the search tools |
| `BROWSER_ZONE` | `mcp_browser` | Browser zone for the `scraping_browser_*` tools |
| `BASE_TIMEOUT` | no limit | Seconds, for the search and dataset tools (search also stops at 55 s) |
| `BASE_MAX_RETRIES` | `0` | Retries for the search and dataset tools on transient errors (0-3) |
| `CONTENT_GATE` | `on` | Asks the user before returning page content that reads like instructions to change the MCP configuration. `off` disables it |
| `BROWSER_FILTERED_SNAPSHOT` | `off` | `on` limits `scraping_browser_snapshot` to buttons, links, and fields |
| `GROUPS` | all tools | Comma-separated group IDs |
| `TOOLS` | all tools | Comma-separated tool names |

## Choosing tools: groups

With no `groups` or `tools` setting, all 30 tools are on. Setting either one limits the server to those tools only. On the hosted server, add `&groups=<ids>` or `&tools=<names>` to the URL; on the local server, set `GROUPS` or `TOOLS`.

Every group also includes `search_engine`, `web_fetch`, and `ask_brightdata_assistant`.

| Group ID | Adds | Tools |
|----------|------|-------|
| `scrapers` | `search_scrapers`, `get_scraper_details`, `run_scraper`, `get_scraper_progress`, `get_scraper_results`, `refresh_scrapers` | 6 |
| `browser` | The `scraping_browser_*` tools | 14 |
| `geo` | `chatgpt_ai_insights` | 1 |
| `advanced_scraping` | `search_engine_batch`, `scrape_batch`, `session_stats` | 3 |

`tools` adds individual tools on top of `groups`. On its own, it enables only the tools listed.

Older group IDs (`ecommerce`, `social`, `business`, `finance`, `research`, `app_stores`, `travel`, `code`) still work and enable the `scrapers` tools. `social` and `business` also add `business_search`, `search_dataset`, and `list_dataset_fields`. Old `web_data_*` names in `tools` also enable the `scrapers` tools.

Examples:

```
https://mcp.brightdata.com/mcp?token=<YOUR_API_KEY>&groups=scrapers,browser
https://mcp.brightdata.com/mcp?token=<YOUR_API_KEY>&tools=search_engine,web_fetch
```

## Verify the setup

Ask the agent to search for something. It should call `search_engine` and return results. If it fails:

- Check the API key in your [account settings](https://brightdata.com/cp/setting/users?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata), or sign in again (`opencode mcp auth brightdata` in OpenCode).
- Check the URL has no typos and the machine can reach `mcp.brightdata.com`.
- On the local server, `spawn npx ENOENT` means Node.js is not installed or not on the PATH.

## Documentation

- [MCP server overview](https://docs.brightdata.com/products/mcp-server/overview)
- [Tools reference](https://docs.brightdata.com/products/mcp-server/tools)
