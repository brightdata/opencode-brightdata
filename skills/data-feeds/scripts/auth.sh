#!/bin/bash
# Bright Data credentials for the skill scripts. Source this file, then call
# bd_require_api_key and/or bd_require_unlocker_zone.
#
# Same order as the Bright Data CLI: environment variable first, then what `bdata login` saved.
# Every skill ships its own copy so it works on its own. Keep the copies identical.

bd_config_dir() {
    case "$(uname -s)" in
        Darwin) printf '%s\n' "$HOME/Library/Application Support/brightdata-cli" ;;
        MINGW*|MSYS*|CYGWIN*)
            local home="${USERPROFILE:-$HOME}"
            if command -v cygpath >/dev/null 2>&1; then home="$(cygpath -u "$home")"; fi
            printf '%s\n' "$home/AppData/Roaming/brightdata-cli" ;;
        *) printf '%s\n' "$HOME/.config/brightdata-cli" ;;
    esac
}

# bd_json_value <file> <key>: print a top-level string value, or nothing.
bd_json_value() {
    [ -r "$1" ] || return 0
    if command -v jq >/dev/null 2>&1; then
        jq -r --arg key "$2" '.[$key] // empty' < "$1" 2>/dev/null | tr -d '\r'
    elif command -v node >/dev/null 2>&1; then
        node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{process.stdout.write(String(JSON.parse(s)[process.argv[1]]??""))}catch{}})' "$2" < "$1"
    fi
}

bd_require_api_key() {
    if [ -z "${BRIGHTDATA_API_KEY:-}" ]; then
        BRIGHTDATA_API_KEY="$(bd_json_value "$(bd_config_dir)/credentials.json" api_key)"
    fi
    if [ -z "$BRIGHTDATA_API_KEY" ]; then
        echo "Error: No Bright Data API key found." >&2
        echo "Run 'bdata login' (or 'bdata login --device' without a browser), or set BRIGHTDATA_API_KEY." >&2
        echo "Get a key from https://brightdata.com/cp/setting/users?utm_source=alg&utm_medium=referral&utm_campaign=oss-repos&utm_content=opencode-brightdata" >&2
        exit 1
    fi
}

bd_require_unlocker_zone() {
    if [ -z "${BRIGHTDATA_UNLOCKER_ZONE:-}" ]; then
        BRIGHTDATA_UNLOCKER_ZONE="$(bd_json_value "$(bd_config_dir)/config.json" default_zone_unlocker)"
    fi
    if [ -z "$BRIGHTDATA_UNLOCKER_ZONE" ]; then
        echo "Error: No Web Unlocker zone found." >&2
        echo "Run 'bdata login --api-key \"\$BRIGHTDATA_API_KEY\"' to create and save one, or set BRIGHTDATA_UNLOCKER_ZONE." >&2
        exit 1
    fi
}
