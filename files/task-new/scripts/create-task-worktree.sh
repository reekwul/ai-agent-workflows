#!/usr/bin/env bash
set -euo pipefail

fail() { printf 'create-task-worktree: %s\n' "$*" >&2; exit 1; }

(( $# >= 3 )) || fail 'usage: create-task-worktree.sh BRANCH BASE DEST [LOCAL_FILE ...]'
branch=$1 base=$2 dest=$3
shift 3


prefix=$(git rev-parse --show-prefix)
[[ -z $prefix && $(git rev-parse --is-inside-work-tree) == true ]] || fail 'run from the source worktree root'
source_root=$(pwd -P)
git check-ref-format "refs/heads/$branch" || fail "invalid branch: $branch"
[[ $branch != -* ]] || fail 'branch must not start with a hyphen'
base_commit=$(git rev-parse --verify --end-of-options "${base}^{commit}")

[[ ! -e $dest && ! -L $dest ]] || fail 'destination already exists'
dest_parent=$(CDPATH= cd -P -- "$(dirname -- "$dest")" && pwd -P)
dest_path="$dest_parent/$(basename -- "$dest")"
case "$dest_path/" in
  "$source_root/"*) fail 'choose a destination outside the source worktree' ;;
esac

safe_path() {
  local root=$1 rest=$2 component
  while [[ $rest == */* ]]; do
    component=${rest%%/*}
    root+=/$component
    [[ ! -L $root && ( ! -e $root || -d $root ) ]] || return 1
    rest=${rest#*/}
  done
  [[ ! -L $root/$rest ]]
}

for file in "$@"; do
  case "/$file/" in
    *//*|*'/../'*|*'/./'*|*/.[gG][iI][tT]/*|*\\*|*:*|*' /'*|*'./'*) fail "invalid relative path: $file" ;;
  esac
  safe_path "$source_root" "$file" && [[ -f $source_root/$file ]] || fail "not a regular local file: $file"
  git check-ignore -q -- "./$file" || fail "source file is not ignored: $file"
done

git_dest=$dest_path
case "${OSTYPE-}" in
  cygwin*|msys*|win32*) git_dest=$(cygpath -am -- "$dest_path") || fail 'cannot convert destination path' ;;
esac

git worktree add -b "$branch" -- "$git_dest" "$base_commit"
printf 'Created worktree: %s (%s)\n' "$dest" "$branch"

for file in "$@"; do
  safe_path "$dest_path" "$file" && [[ ! -e $dest_path/$file ]] || fail "unsafe or existing destination: $file"
  git -C "$git_dest" check-ignore -q -- "./$file" || fail "destination file is not ignored: $file"
done

umask 077
for file in "$@"; do
  if [[ $file == */* ]]; then
    mkdir -p -- "$dest_path/${file%/*}"
  fi
  (set -o noclobber; cat -- "$source_root/$file" > "$dest_path/$file")
done

printf 'Copied %s approved local file(s).\n' "$#"
