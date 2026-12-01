# Pipelines Reference

`bdata pipelines` runs any of Bright Data's pre-built scrapers (Amazon, LinkedIn, Instagram, TikTok, YouTube, Reddit, Google Maps, and over a thousand more sites) and returns structured records.

Every run follows the same three steps: find the scraper, check its input fields, run it.

The old type syntax (`bdata pipelines amazon_product <url>`, `bdata pipelines list`) was removed in CLI 0.4.0. Always start with `bdata pipelines search`.

## 1. Find a scraper

```bash
bdata pipelines search amazon product
bdata pipelines search linkedin people profiles --limit 5
```

Each result has a `dataset_id` (starts with `gd_`), a name, the site's domain, and its collection methods. Search by site plus data type ("youtube comments", "google maps reviews") to get the right scraper first.

## 2. Check the input fields

```bash
# List the scraper's collection methods
bdata pipelines info gd_l7q7dkf244hwjntr0

# Show one method's input fields (required ones are marked) and an example input
bdata pipelines info gd_l7q7dkf244hwjntr0 collect_by_url
```

Collection methods:

| Method | Input | Returns |
|--------|-------|---------|
| `collect_by_url` | One or more URLs of the pages you want | One record per URL |
| `discover_by_*` (for example `discover_by_keyword`, `discover_by_profile_url`) | A keyword, profile, category, or other seed | Every record found for that seed, up to `--limit-per-input` |

Every record is billed, so keep `--limit-per-input` low when you try a `discover_by_*` method.

## 3. Run it

```bash
# A URL
bdata pipelines run gd_l7q7dkf244hwjntr0 collect_by_url "https://www.amazon.com/dp/B0CHWRXH8B"

# Input fields as flags (names from "pipelines info")
bdata pipelines run gd_lwdb4vjm1ehb499uxs collect_by_url --keyword laptop --url https://www.amazon.com

# Discovery with a cap on billed records
bdata pipelines run gd_l7q7dkf244hwjntr0 discover_by_keyword --keyword "light bulb" --limit-per-input 5

# Several input records as JSON, or from a file
bdata pipelines run gd_l7q7dkf244hwjntr0 discover_by_keyword --input '[{"keyword":"light bulb"},{"keyword":"dog toys"}]'
bdata pipelines run gd_l7q7dkf244hwjntr0 collect_by_url --input @inputs.json
```

`run` waits until the records are ready, up to 600 seconds by default. Change it with `--timeout <seconds>` or `BRIGHTDATA_POLLING_TIMEOUT`.

## Long runs

```bash
# Start without waiting: prints a snapshot ID (starts with sd_)
bdata pipelines run gd_l7q7dkf244hwjntr0 collect_by_url "https://www.amazon.com/dp/B0CHWRXH8B" --async

# Check it, or wait for it
bdata pipelines status <snapshot_id>
bdata pipelines status <snapshot_id> --wait --timeout 1200

# Get the records
bdata pipelines results <snapshot_id>
```

A finished run can report `records: 0` with an error code such as `dead_page` when the URL no longer exists. Check the URL before running it again.

## Output

```bash
# JSON (default)
bdata pipelines run <dataset_id> collect_by_url "<url>"

# CSV, NDJSON, or JSONL
bdata pipelines run <dataset_id> collect_by_url "<url>" --format csv
bdata pipelines results <snapshot_id> --format ndjson

# Save to a file
bdata pipelines run <dataset_id> collect_by_url "<url>" -o records.json
```

## Common scrapers

IDs can change. Confirm with `bdata pipelines search` before you rely on one.

| Scraper | `dataset_id` | Methods |
|---------|--------------|---------|
| Amazon products | `gd_l7q7dkf244hwjntr0` | `collect_by_url`, `discover_by_keyword`, `discover_by_category_url`, `discover_by_best_sellers_url`, `discover_by_upc` |
| Amazon products search | `gd_lwdb4vjm1ehb499uxs` | `collect_by_url` (`--keyword`, `--url`) |
| LinkedIn people profiles | `gd_l1viktl72bvl7bjuj0` | `collect_by_url` |
| Instagram profiles | `gd_l1vikfch901nx3by4` | `collect_by_url`, `discover_by_user_name` |
| TikTok posts | `gd_lu702nij2f790tmv9h` | `collect_by_url`, `discover_by_keyword`, `discover_by_profile_url`, `discover_by_url` |
| YouTube comments | `gd_lk9q0ew71spt1mxywf` | `collect_by_url` |
| Google Maps reviews | `gd_luzfs1dn2oa0teb81` | `collect_by_url` |

## How pipelines work

1. `run` sends the input to `/datasets/v3/trigger` with the `dataset_id` and method, and receives a `snapshot_id`.
2. It polls `/datasets/v3/progress/{snapshot_id}` until the run is no longer `starting`, `building`, or `running`.
3. It downloads the records from `/datasets/v3/snapshot/{snapshot_id}` in the requested format.

The scraper list comes from Bright Data's public catalog and refreshes daily. Run `bdata pipelines refresh` to reload it now.
