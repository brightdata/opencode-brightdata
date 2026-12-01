# Bright Data MCP Tools Reference

All 30 tools of the Bright Data MCP server, by group. With no `groups` or `tools` setting, every tool is on.

There are no `web_data_*` tools any more. The six pre-built scraper tools replaced them and cover 1,200+ sites with one flow.

## Search and pages

`search_engine`, `web_fetch`, and `ask_brightdata_assistant` are in every group. The batch tools and `session_stats` are in `advanced_scraping`.

| Tool | Parameters | Notes |
|------|------------|-------|
| `search_engine` | `query` (required), `engine` (`bing` default, or `google`), `country`, `page` (from 0), `time_range` (`hour`, `day`, `week`, `month`, `year`, `any`) | JSON organic results: link, title, description. Stops at 55 seconds |
| `search_engine_batch` | `queries` (up to 5) | JSON array in input order, with a result or an error per query |
| `web_fetch` | `url` (required), `format` (`markdown` default, `text`, `html`, `ld_json`), `snapshot_id`, `start` | No JavaScript rendering. Cuts pages at 40,000 characters: call again with `snapshot_id` and `start` from `next` to read the rest at no extra cost. Refuses pages over 20 MB |
| `scrape_batch` | `urls` (up to 5), `format` | 40,000 characters in total, shared between the pages; each cut page has a `next` for `web_fetch` |
| `session_stats` | none | Tool usage counts for the current session |
| `ask_brightdata_assistant` | `question` (required), `dialog_id` | Bright Data's support assistant, for questions about Bright Data products, APIs, zones, and errors. Pass `dialog_id` for a follow-up |

## Pre-built scrapers (`scrapers` group)

| Tool | Parameters | Notes |
|------|------------|-------|
| `search_scrapers` | `query` (required), `limit` | Finds scrapers by site or data type. Returns `dataset_id`, name, domain, and collection methods |
| `get_scraper_details` | `dataset_id`, `method` (both required) | Description, input fields, `sample_input`, and main output fields for one method |
| `run_scraper` | `dataset_id`, `method`, `input` (all required), `limit_per_input` | `input` is a list of objects shaped like `sample_input`. Waits up to 45 seconds, then returns a `snapshot_id` if still running. Billed per record |
| `get_scraper_progress` | `snapshot_id` | Status: starting, running, ready, failed, or canceled |
| `get_scraper_results` | `snapshot_id` | Records of a finished run, or status `running` if not ready |
| `refresh_scrapers` | none | Reloads the scraper list now instead of waiting for the daily refresh |

## Companies, people, and LinkedIn data

On by default, and in the `social` and `business` groups.

| Tool | Parameters | Notes |
|------|------------|-------|
| `business_search` | `category` (`company` or `people`, required), `query` (required), `mode` (`instant` default, `smart`, `ludicrous`), `view`, `offset`, `limit` | Ranked records by description or criteria, up to 10 per call. Each call is billed. `meta.matched` is a lower bound, not a total. Needs an account with a business email |
| `list_dataset_fields` | `dataset_id` | Filterable fields of a dataset. Call before `search_dataset` |
| `search_dataset` | `dataset_id`, `filter` (both required), `size`, `sort`, `search_after` | Exact filters on raw fields, up to 10 records per call. Page with `search_after` |

`list_dataset_fields` and `search_dataset` accept three datasets: `gd_l1viktl72bvl7bjuj0` (LinkedIn people profiles), `gd_me5ppxjr2ge6icjuh0` (LinkedIn people profiles, contact-enriched), and `gd_l1vikfnt1wgvvqz95w` (LinkedIn company information).

## AI answers (`geo` group)

| Tool | Parameters | Notes |
|------|------------|-------|
| `chatgpt_ai_insights` | `prompt` (required) | ChatGPT's answer as markdown, with citations. For brand visibility checks and LLM-as-a-judge |

## Browser automation (`browser` group)

| Tool | Description |
|------|-------------|
| `scraping_browser_navigate` | Open or reuse a browser session and go to a URL |
| `scraping_browser_go_back` | Go back |
| `scraping_browser_go_forward` | Go forward |
| `scraping_browser_snapshot` | ARIA snapshot of the page listing interactive elements with refs. Required before ref-based actions |
| `scraping_browser_click_ref` | Click an element by ref from the latest snapshot |
| `scraping_browser_type_ref` | Type into an element by ref; optionally press Enter |
| `scraping_browser_fill_form` | Fill several form fields by ref in one call |
| `scraping_browser_screenshot` | Screenshot of the current page; optional `full_page` |
| `scraping_browser_get_text` | Text content of the page body |
| `scraping_browser_get_html` | HTML of the current page |
| `scraping_browser_scroll` | Scroll to the bottom of the page |
| `scraping_browser_scroll_to_ref` | Scroll an element into view |
| `scraping_browser_wait_for_ref` | Wait for an element to become visible, with an optional timeout |
| `scraping_browser_network_requests` | Network requests since page load: method, URL, status |

Refs come from the latest snapshot. After a click or navigation changes the page, take a new snapshot before the next ref-based action.
