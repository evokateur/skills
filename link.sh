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
case ${1-} in
    --unlink)
        action=Unlink
        script_name=unlink.sh
        shift
        ;;
    --clean)
        action=Clean
        script_name=clean.sh
        shift
        ;;
esac

discover_skills() {
    local directory
    for directory in "$1"/*; do
        [[ -d $directory ]] || continue
        if [[ -f $directory/SKILL.md ]]; then
            skills+=("$directory")
        elif [[ ! -L $directory ]]; then
            discover_skills "$directory"
        fi
    done
}

resolve_skill() {
    local selection=$1 source match=
    if [[ $selection == */* || $selection == . || $selection == .. ]]; then
        # Work back to the containing directory if the path ends in a filename.
        while [[ ! -d $selection ]]; do
            selection=$(dirname -- "$selection")
        done
        selection=$(CDPATH= cd -P -- "$selection" && pwd -P) || return 1
        for source in "${skills[@]}"; do
            if [[ $selection == "$source" || $selection == "$source/"* ]]; then
                printf '%s\n' "$source"
                return
            fi
        done
        return 1
    fi

    for source in "${skills[@]}"; do
        [[ ${source##*/} == "$selection" ]] || continue
        if [[ -n $match ]]; then
            return 2
        fi
        match=$source
    done
    [[ -n $match ]] || return 1
    printf '%s\n' "$match"
}

prompt() {
    local skill=$1 location=$2 choices=${3:-y/n/Y/N}
    while true; do
        printf '%s %s in %s? [%s] ' "$action" "$skill" "$location" "$choices" >&2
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
    elif [[ $action != Link ]]; then
        rm -- "$destination"
        printf 'Removed link for %s in %s\n' "$skill" "$location"
    else
        mkdir -p -- "$directory"
        ln -s -- "$source" "$directory/"
        printf 'Linked %s in %s\n' "$skill" "$location"
    fi
}

if [[ $action == Clean ]]; then
    if (( $# != 0 )); then
        printf 'Usage: %s\n' "$script_name" >&2
        exit 2
    fi
    for directory in "${install_dirs[@]}"; do
        location="~${directory#"$HOME"}"
        for destination in "$directory"/*; do
            [[ -L $destination && ! -e $destination ]] || continue
            target=$(readlink "$destination") || continue
            [[ $target == "$skills_dir/"* ]] || continue
            prompt "${destination##*/}" "$location" y/n
            [[ ! -e $destination && $(readlink "$destination" 2>/dev/null) == "$target" ]] || continue
            apply_answer "$destination" "$directory" "$destination" "$location" "$answer"
        done
    done
    exit 0
fi

if (( $# > 1 )); then
    printf 'Usage: %s [skill-name-or-path]\n' "$script_name" >&2
    exit 2
fi

if (( $# == 0 )); then
    skills=("$skills_dir"/*)
else
    skills=()
    discover_skills "$skills_dir"
    if [[ ${skills[0]+set} ]] && selected_skill=$(resolve_skill "$1"); then
        skills=("$selected_skill")
    else
        case $? in
            2) printf 'Multiple skills named %s. Specify a path.\n' "$1" >&2 ;;
            *) printf 'Unknown skill: %s\n' "$1" >&2 ;;
        esac
        exit 2
    fi
fi

for source in "${skills[@]}"; do
    [[ -f $source/SKILL.md ]] || continue
    skill=${source##*/}

    answer=
    for directory in "${install_dirs[@]}"; do
        destination="$directory/$skill"
        if [[ $action == Unlink ]]; then
            [[ -L $destination ]] || continue
            if (( $# == 0 )); then
                [[ $destination -ef $source ]] || continue
            fi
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
