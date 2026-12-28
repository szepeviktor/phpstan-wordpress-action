#!/usr/bin/env bash
set -euo pipefail

cd "$GITHUB_WORKSPACE"

config="$PHPSTAN_WP_TOOLS/action.neon"
extension="$PHPSTAN_WP_TOOLS/vendor/szepeviktor/phpstan-wordpress/extension.neon"
if [[ ! -f "$extension" ]]; then
    echo 'WordPress extension was not installed.' >&2
    exit 1
fi

project_config="$ACTION_CONFIGURATION"
if [[ -z "$project_config" ]]; then
    for candidate in phpstan.neon phpstan.neon.dist phpstan.dist.neon; do
        if [[ -f "$candidate" ]]; then
            project_config="$candidate"
            break
        fi
    done
fi

{
    echo 'includes:'
    printf '    - %s\n' "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_SLASHES);' "$extension")"
    if [[ -n "$project_config" ]]; then
        if [[ ! -f "$project_config" ]]; then
            echo "Configuration file not found: $project_config" >&2
            exit 1
        fi
        config_path="$(realpath "$project_config")"
        printf '    - %s\n' "$(php -r 'echo json_encode($argv[1], JSON_UNESCAPED_SLASHES);' "$config_path")"
    fi
} > "$config"

command=(php "$PHPSTAN_WP_TOOLS/vendor/bin/phpstan" analyse --no-progress --configuration="$config")

if [[ -n "$ACTION_LEVEL" ]]; then
    command+=(--level="$ACTION_LEVEL")
elif [[ -z "$project_config" ]]; then
    command+=(--level=5)
fi

if [[ -n "$ACTION_AUTOLOAD_FILE" ]]; then
    if [[ ! -f "$ACTION_AUTOLOAD_FILE" ]]; then
        echo "Autoload file not found: $ACTION_AUTOLOAD_FILE" >&2
        exit 1
    fi
    command+=(--autoload-file="$(realpath "$ACTION_AUTOLOAD_FILE")")
fi

paths=()
while IFS= read -r path || [[ -n "$path" ]]; do
    [[ -z "$path" ]] || paths+=("$path")
done <<< "$ACTION_PATHS"

if (( ${#paths[@]} == 0 )) && [[ -z "$project_config" ]]; then
    paths=(.)
fi

command+=("${paths[@]}")
"${command[@]}"
