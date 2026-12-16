#!/usr/bin/env bats
# Every long flag a script lists in its usage text must be described in
# SKILL.md or README.md, so the skill never misses a flag the script has.
load helpers

setup() {
  ROOT="$(phi_repo_root)"
}

# Tracked scripts whose usage text starts with a "Usage:" line.
usage_scripts() {
  local f
  git -C "$ROOT" ls-files 'scripts/*.sh' install.sh | while IFS= read -r f; do
    if grep -q '^Usage:' "$ROOT/$f"; then
      printf '%s\n' "$f"
    fi
  done
}

# Long flags in the usage text: from the "Usage:" line to the heredoc end.
usage_flags() {
  sed -n '/^Usage:/,/^USAGE$/p' "$ROOT/$1" | grep -oE -- '--[a-z][a-z-]*[a-z]' | sort -u
}

@test "the flag check finds scripts with usage text" {
  run usage_scripts
  [ "$status" -eq 0 ]
  has "scripts/collect.sh"
  has "scripts/interactive.sh"
}

@test "every long flag in a script's usage text appears in SKILL.md or README.md" {
  local f flag missing=""
  while IFS= read -r f; do
    while IFS= read -r flag; do
      if ! grep -qE -- "(^|[^a-z-])${flag}([^a-z-]|\$)" "$ROOT/SKILL.md" "$ROOT/README.md"; then
        missing="${missing} ${f}:${flag}"
      fi
    done < <(usage_flags "$f")
  done < <(usage_scripts)
  if [ -n "$missing" ]; then
    echo "undocumented flags:${missing}"
    return 1
  fi
}
