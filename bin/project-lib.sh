#!/bin/bash
# Shared git-repo discovery for project pickers (fuzzel-project, fzf-project).
#
# Usage:
#   source project-lib.sh
#   project_entries [ROOT...]      # default root: ~/Code
#
# On success sets parallel arrays:
#   PROJECT_DIRS        absolute repo paths (sorted, unique)
#   PROJECT_LABELS      display name, without markup
#   PROJECT_CATEGORIES  first path component under the root, lowercased
# and PROJECT_ROOTS (normalized roots that were searched).
# Returns non-zero when no repos were found.

# Print working dir of every repo (dirs containing .git). fd is parallel and
# much faster than find on cold caches; fall back to find when fd is absent.
repo_dirs() {
    local root=$1
    if command -v fd >/dev/null 2>&1; then
        fd --hidden --type d --no-ignore '^\.git$' "$root" 2>/dev/null |
            sed 's:/\.git/$::'
    else
        find "$root" -type d -name .git -prune -printf '%h\n' 2>/dev/null
    fi
}

project_entries() {
    local root dir rel category name key label
    local -a roots=("$@")
    [[ ${#roots[@]} -eq 0 ]] && roots=("$HOME/Code")

    PROJECT_DIRS=()
    PROJECT_LABELS=()
    PROJECT_CATEGORIES=()
    PROJECT_ROOTS=()
    declare -gA __project_category=()
    declare -gA __project_name_count=()
    declare -gA __project_used=()

    for root in "${roots[@]}"; do
        root="${root/#\~/$HOME}"
        [[ -d "$root" ]] || continue
        PROJECT_ROOTS+=("$root")
        while IFS= read -r dir; do
            [[ -n "$dir" ]] || continue
            PROJECT_DIRS+=("$dir")
            if [[ "$dir" == "$root" ]]; then
                __project_category["$dir"]=$(basename "$root")
            else
                rel="${dir#"$root"/}"
                __project_category["$dir"]="${rel%%/*}"
            fi
        done < <(repo_dirs "$root")
    done

    [[ ${#PROJECT_DIRS[@]} -gt 0 ]] || return 1

    mapfile -t PROJECT_DIRS < <(printf '%s\n' "${PROJECT_DIRS[@]}" | sort -u)

    # Count category/name pairs so same-category duplicates get a parent prefix.
    for dir in "${PROJECT_DIRS[@]}"; do
        key="${__project_category["$dir"],,}/$(basename "$dir")"
        __project_name_count["$key"]=$(( ${__project_name_count["$key"]:-0} + 1 ))
    done

    for dir in "${PROJECT_DIRS[@]}"; do
        category="${__project_category["$dir"],,}"
        name=$(basename "$dir")
        key="$category/$name"
        if (( __project_name_count["$key"] > 1 )); then
            label="$(basename "$(dirname "$dir")")/$name"
        else
            label="$name"
        fi

        # Still colliding (same parent name in different roots): use ~ path.
        if [[ -n ${__project_used["$category/$label"]:-} ]]; then
            label="${dir/#$HOME/~}"
        fi
        __project_used["$category/$label"]=1
        PROJECT_LABELS+=("$label")
        PROJECT_CATEGORIES+=("$category")
    done
}
