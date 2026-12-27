#!/usr/bin/env bash
# Sanity checks for the dotfiles. Run locally or in CI: ./test.sh
# Catches leaked secrets, syntax errors and configs that fail to load.
# It does not check that aliases or tools behave, only that nothing is broken.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

fails=0
ok()   { echo "ok    $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
skip() { echo "skip  $1 ($2 not installed)"; }
check() { # check <name> <command...>
  local name=$1; shift
  if out=$("$@" 2>&1); then ok "$name"; else fail "$name"; echo "$out" | sed 's/^/        /'; fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Secrets: the repo is public.
if command -v gitleaks >/dev/null; then
  check "secrets (gitleaks)" gitleaks detect --no-banner --redact -v
else
  skip "secrets" gitleaks
fi

# Syntax
if command -v fish >/dev/null; then
  for f in .config/fish/config.fish .config/fish/completions/*.fish; do
    check "fish -n $f" fish -n "$f"
  done
else
  skip "fish syntax" fish
fi

check "python .pythonrc.py" python3 -c "import ast; ast.parse(open('.pythonrc.py').read())"

for f in .bash_profile .bashrc .bash_prompt .bash_environments .exports .aliases \
         .functions .dockerfunc .profile .osx bootstrap.sh bin/*; do
  check "bash -n $f" bash -n "$f"
done

if command -v jq >/dev/null; then
  for f in .eslintrc .jshintrc; do check "json $f" jq empty "$f"; done
else
  skip "json" jq
fi

check "yaml .rubocop.yml" ruby -ryaml -e 'YAML.load_file(".rubocop.yml")'
check "git config .gitconfig" git config --file .gitconfig --list

# tmux: load the config on a throwaway server. tpm is not installed in CI, so ignore
# the messages about it.
if command -v tmux >/dev/null; then
  tmux_check() {
    export HOME=$tmp
    tmux -L dotfiles-test -f /dev/null new-session -d 'sleep 5' || return 1
    msgs=$(tmux -L dotfiles-test source-file "$PWD/.tmux.conf" 2>&1 \
      | grep -vE 'TMUX_PLUGIN_MANAGER_PATH|tpm')
    tmux -L dotfiles-test kill-server 2>/dev/null
    [ -z "$msgs" ] || { echo "$msgs"; return 1; }
  }
  check "tmux loads .tmux.conf" tmux_check
else
  skip "tmux load" tmux
fi

# Bootstrap into an empty HOME, then load the fish config from there.
smoke() {
  HOME=$tmp/home NO_PULL=1 bash bootstrap.sh -p >/dev/null || return 1
  out=$(env -i HOME="$tmp/home" PATH=/usr/bin:/bin "$(command -v fish)" -c 'source ~/.config/fish/config.fish' 2>&1) || return 1
  [ -z "$out" ] || { echo "$out"; return 1; }
}
mkdir -p "$tmp/home"
if command -v fish >/dev/null; then
  check "bootstrap + fish startup (empty HOME)" smoke
else
  skip "bootstrap smoke" fish
fi

echo
[ "$fails" -eq 0 ] && echo "all checks passed" || echo "$fails check(s) failed"
exit $((fails > 0))
