set shell := ["bash", "-euo", "pipefail", "-c"]

# Every JSON file at the root is a preset other repositories can extend

presets := `git ls-files '*.json' | tr '\n' ' '`

# List recipes
default:
    @just --list

# Everything CI runs. CI calls this recipe and nothing else.
check: fmt-check lint validate resolve

# Format every file treefmt knows
fmt:
    treefmt

# Fail when a file is unformatted. treefmt rewrites it first, so `git diff` shows the fix.
fmt-check:
    treefmt --ci

# Static analysis, warnings are errors
lint:
    statix check .
    git ls-files -z '*.nix' | xargs -0 awk 'FNR == 1 { prev = "" } /#[[:space:]]*deadnix:[[:space:]]*skip/ && prev !~ /HACK\(https?:\/\// { printf "%s:%d: deadnix: skip needs a HACK(<issue URL>) comment on the line above. Prefer deleting the binding.\n", FILENAME, FNR; bad = 1 } { prev = $0 } END { exit bad }'
    zizmor --offline .
    typos

# Check each preset's keys and values against Renovate's own schema
validate:
    renovate-config-validator --strict --no-global {{ presets }}

# AIDEV-NOTE: the validator accepts a name in `extends` that does not exist, and Renovate exits 0 on a config it refuses, so only the resolved config in its log proves a preset can be read
# Have Renovate itself read each preset, with everything it extends
resolve:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -r "$work"' EXIT
    failed=0
    for preset in {{ presets }}; do
        repo="$work/${preset%.json}"
        mkdir "$repo"
        cp "$preset" "$repo/renovate.json"
        (cd "$repo" && LOG_LEVEL=info LOG_FORMAT=json RENOVATE_BASE_DIR="$work/base" \
            renovate --platform=local --dry-run=extract --print-config=true) > "$repo.log"
        if jq -e -s 'any(.[]; .msg | startswith("Full resolved config"))' "$repo.log" > /dev/null; then
            echo "$preset: resolved"
        else
            echo "$preset: Renovate cannot read it: $(jq -r '.err.validationError // empty' "$repo.log")" >&2
            failed=1
        fi
    done
    exit "$failed"
