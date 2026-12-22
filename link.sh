#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
skills_dir="$repo_dir/skills"
install_dirs=(
    "$HOME/.agents/skills"
    "$HOME/.claude/skills"
)

action=Link
script_name=link.sh
if [[ ${1-} == --unlink ]]; then
    action=Unlink
    script_name=unlink.sh
    shift
fi

resolve_skill() {
    local selection=$1
    if [[ $selection == */* || $selection == . || $selection == .. ]]; then
        # Work back to the containing directory if the path ends in a filename.
        while [[ ! -d $selection ]]; do
            selection=$(dirname -- "$selection")
        done
        selection=$(CDPATH= cd -P -- "$selection" && pwd -P) || return 1
        [[ $selection == "$skills_dir/"* ]] || return 1
        selection=${selection#"$skills_dir/"}
        selection=${selection%%/*}
    fi

    [[ -n $selection && $selection != .* && -f $skills_dir/$selection/SKILL.md ]] || return 1
    printf '%s\n' "$skills_dir/$selection"
}

skills=("$skills_dir"/*)
if (( $# > 1 )); then
    printf 'Usage: %s [skill-name-or-path]\n' "$script_name" >&2
    exit 2
fi
if (( $# == 1 )); then
    if ! selected_skill=$(resolve_skill "$1"); then
        printf 'Unknown skill: %s\n' "$1" >&2
        exit 2
    fi
    skills=("$selected_skill")
fi

prompt() {
    local skill=$1 location=$2
    while true; do
        printf '%s %s in %s? [y/n/Y/N] ' "$action" "$skill" "$location" >&2
        if ! IFS= read -r answer; then
            printf '\nInput ended while prompting for %s.\n' "$skill" >&2
            exit 1
        fi
        if [[ ! -t 0 ]]; then
            printf '\n' >&2
        fi
        case "$answer" in
            y|n|Y|N) return ;;
        esac
    done
}

apply_answer() {
    local source=$1 directory=$2 destination=$3 location=$4 choice=$5
    local skill=${source##*/}

    if [[ $choice == n || $choice == N ]]; then
        printf 'Skipped %s in %s\n' "$skill" "$location"
    elif [[ $action == Unlink ]]; then
        rm -- "$destination"
        printf 'Removed link for %s in %s\n' "$skill" "$location"
    else
        mkdir -p -- "$directory"
        ln -s -- "$source" "$directory/"
        printf 'Linked %s in %s\n' "$skill" "$location"
    fi
}

for source in "${skills[@]}"; do
    [[ -f $source/SKILL.md ]] || continue
    skill=${source##*/}

    answer=
    for directory in "${install_dirs[@]}"; do
        destination="$directory/$skill"
        if [[ $action == Unlink ]]; then
            [[ -L $destination ]] || continue
        else
            [[ ! -e $destination && ! -L $destination ]] || continue
        fi

        location="~${directory#"$HOME"}"
        if [[ $answer != Y && $answer != N ]]; then
            prompt "$skill" "$location"
        fi
        apply_answer "$source" "$directory" "$destination" "$location" "$answer"
    done
done
