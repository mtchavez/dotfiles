### PATH ###
set default_path /usr/bin /usr/sbin /bin /sbin
set homebrew /opt/homebrew/bin /opt/homebrew/sbin /usr/local/bin
set home_bin $HOME/bin

set -gx ASDF_DATA_DIR $HOME/.asdf
set asdf_shims $ASDF_DATA_DIR/shims

### Ruby
# . (rbenv init -|psub)
# set rbenv_paths $HOME/.rbenv/shims

### Go
set -gx GOPATH $HOME/go
set go_paths $GOPATH/bin

### Rust
set rust_paths $HOME/.cargo/bin

### Node
set pnpm_home /Users/mtchavez/Library/pnpm
set -gx PNPM_HOME $pnpm_home

### Python
set python_paths /opt/homebrew/opt/python/libexec/bin

### Set PATH
set -gx PATH $asdf_shims $go_paths $rust_paths $python_paths $homebrew $home_bin $pnpm_home $default_path

### Python ###
set -e PYTHON_VERSION
set -g VIRTENV $HOME/.virtualenvs
set -g WORKON_HOME $HOME/.virtualenvs
set -g PYTHONSTARTUP $HOME/.pythonrc.py

### Elixir ###
set -gx ERL_AFLAGS -kernel shell_history enabled

### Editor ###
set -x EDITOR vim -f

### Git ###
set -x GIT_TERMINAL_PROMPT 1

### EZA ###
set -x EZA_ICONS_AUTO on
set -x EZA_CONFIG_DIR $HOME/.config/eza

### Prompt ###
set -g fish_prompt_pwd_dir_length 2

### The Fuck ###
# thefuck --alias | source

### FZF ###
set -x FZF_TMUX 1
# set -U FZF_FIND_FILE_COMMAND "ag -l --hidden --ignore .git"
set -x FZF_DEFAULT_COMMAND 'rg --files --hidden --smart-case --glob "!.git/*,!*.log,!node_modules/*,!_build/*,!deps/*,!priv/*"'

### Aliases ###

# EZA
alias ls eza

# Rehash fish configs quickly - doesn't truly reload, launches a new shell, but results the same
alias reload 'exec fish -l'

# Ruby
alias b bundle
alias be "bundle exec"
alias rk rake
alias rb ruby

# IP addresses
alias ip "dig +short myip.opendns.com @resolver1.opendns.com"
alias localip "ipconfig getifaddr en0"
alias ips "ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# Flush Directory Service cache
alias flush "sudo dscacheutil -flushcache; and sudo killall -HUP mDNSResponder"

# Vagrant
alias v vagrant
alias vag vagrant

#
# Compose Helpers
#
# NOTE: this overrides 'dc' which is a reverse polish notation calculator
alias dc docker-compose
alias dcr "docker-compose run --rm"
alias dcs "docker-compose stop"
alias dcrm "docker-compose rm -f"

#
# Sys helpers
#
alias lsports "lsof -iTCP -sTCP:LISTEN -P"

# IP
alias ip "dig +short myip.opendns.com @resolver1.opendns.com"
alias localip "ipconfig getifaddr en0"
alias ips "ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# HTTP
alias sniff "sudo ngrep -d 'en1' -t '^(GET|POST) ' 'tcp and port 80'"
alias httpdump "sudo tcpdump -i en1 -n -s 0 -w - | grep -a -o -E \"Host\: .*|GET \/.*\""
alias urlencode 'python -c "import urllib.parse; import sys; print(urllib.parse.quote(sys.argv[1], safe=\"\"));"'

#
# Utility functions
#
function psapp
    ps -ax | grep -i "$argv" | grep -i -v "grep.*$argv" | awk '{print $1}'
end

function digga
    dig +nocmd "$argv" any +multiline +noall +answer
end

function killapp
    kill (psapp $argv)
end

function mkp
    mkdir -p $argv
    cd $argv
end

# Docker

function dcleanup
    docker rm -v (docker ps --filter "status=exited" -q 2>/dev/null) 2>/dev/null
    docker rmi (docker images --filter "dangling=true" -q 2>/dev/null) 2>/dev/null
    docker rm (docker ps -a --filter "status=dead" -f -q 2> /dev/null) 2>/dev/null
end

function dprune
    docker system prune
end

function dce
    set service $argv[1]
    set entrypoint $argv[2..-1]
    docker-compose run --rm --entrypoint "$entrypoint" "$service"
end

function dremstop
    set state (docker inspect --format "{{.State.Running}}" $argv 2>/dev/null)

    if test "$state" = false
        docker rm $argv
    end
end

#
# Load custom
#
if test -d ~/.config/fish/custom
    for customfile in ~/.config/fish/custom/*.fish
        source $customfile
    end
end

#
# Load ASDF Version Manager if exists and is asked for
#
if test -z $ASDF_DATA_DIR
    set _asdf_shims "$HOME/.asdf/shims"
else
    set _asdf_shims "$ASDF_DATA_DIR/shims"
end

# Do not use fish_add_path (added in Fish 3.2) because it
# potentially changes the order of items in PATH
if not contains $_asdf_shims $PATH
    set -gx --prepend PATH $_asdf_shims
end
set --erase _asdf_shims

#
# Direnv hook
#
if test -f /opt/homebrew/bin/direnv
    eval (direnv hook fish)
end

#
# Jenv init
#
if test -f /opt/homebrew/bin/jenv
    status --is-interactive; and source (jenv init -|psub)
end

#
# If using starship cross shell prompt, initialize it.
#
if test -f /opt/homebrew/bin/starship
    starship init fish | source
end

# ZVM
set -gx ZVM_INSTALL "$HOME/.zvm/self"
set -gx PATH "$HOME/.zvm/bin" $PATH
set -gx PATH $PATH "$ZVM_INSTALL"

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

# set -x EMSDK_QUIET 1
# source "/Users/mtchavez/Exercism/zig/emsdk/emsdk_env.fish"

### zoxide ###
if type -q zoxide
    zoxide init fish | source
end

set -gx PATH "$HOME/.local/bin" $PATH
