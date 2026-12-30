# Dotfiles

My macOS dotfiles: fish, tmux, git and a few language and tool configs.
Based on [Mathias Bynens's dotfiles](https://github.com/mathiasbynens/dotfiles)
with the refinements I use day to day.

`v1.0.0` is the snapshot from before the v2 refresh.

## Installation

### Using Git and the bootstrap script

You can clone the repository wherever you want. (I like to keep it in `~/workspace/dotfiles`.) The bootstrap script pulls the latest version and copies the files to your home folder with `rsync`.

```bash
git clone https://github.com/mtchavez/dotfiles.git && cd dotfiles && source bootstrap.sh
```

To update, `cd` into your local `dotfiles` repository and then:

```bash
source bootstrap.sh
```

Alternatively, to update while avoiding the confirmation prompt:

```bash
set -- -f; source bootstrap.sh
```

To copy the files without pulling first (for example from a branch or in CI), set `NO_PULL`:

```bash
NO_PULL=1 bash bootstrap.sh -p
```

`bootstrap.sh` only adds and overwrites files. It never deletes anything, so remove files this repo no longer ships (like `~/coffeelint.json`) by hand.

### Git-free install

To install these dotfiles without Git:

```bash
cd; curl -#L https://github.com/mtchavez/dotfiles/tarball/master | tar -xzv --strip-components 1 --exclude={README.md,bootstrap.sh,test.sh,.github,.gitleaks.toml}
```

To update later on, just run that command again.

## Requirements

These dotfiles only manage configuration. Installing the tools themselves (Homebrew packages and apps) is handled by a separate machine provisioning repo. The configs expect: fish, tmux, mise, starship, zoxide, eza, fzf, direnv, jenv, lazygit, sesh, rmpc and Ghostty.

- **fish** is the main shell. The config is `~/.config/fish/config.fish`.
- **tmux** uses [tpm](https://github.com/tmux-plugins/tpm). Install tpm with `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, start tmux, then press `prefix + I` to install the plugins.
- **Ghostty** provides the `ghostty` terminfo that `.tmux.conf` sets as `default-terminal`. Without it, tmux fails to start.

## Local overrides and secrets

Anything machine specific or secret goes in `~/.config/fish/custom/*.fish`. `config.fish` sources every file in that folder, and the repo ignores everything in it except `.gitkeep`. For example, put API keys in `~/.config/fish/custom/private-env.fish`:

```fish
set -gx SOME_API_KEY "..."
```

Keep git credentials and keys out of this repository.

## Git

`.gitconfig` fetches over HTTPS and pushes over SSH (`pushInsteadOf`). A new machine can clone public repos with no key, but you need an SSH key on GitHub to push.

`user.name`, `user.email` and `signingkey` are mine. Change them if you use this repo yourself.

## Testing

```bash
./test.sh
```

It checks for leaked secrets ([gitleaks](https://github.com/gitleaks/gitleaks)), shell, Python, JSON and YAML syntax, that `.gitconfig` and `.tmux.conf` load, and that `bootstrap.sh` plus `config.fish` work in an empty home directory. GitHub Actions runs the same script on every pull request. It cannot tell you whether aliases or tools behave, only that nothing is broken.

## macOS defaults (legacy)

`.osx` is Mathias's script for macOS defaults. It is not run by `bootstrap.sh`, and many of its settings (Dashboard, old Safari options, hibernation) are outdated. Read it before running `./.osx`.

## Feedback

Suggestions and improvements are welcome in the [issues](https://github.com/mtchavez/dotfiles/issues).

## Mostly Authored By

| [![twitter/mathias](http://gravatar.com/avatar/24e08a9ea84deb17ae121074d0f17125?s=70)](http://twitter.com/mathias "Follow @mathias on Twitter") |
|---|
| [Mathias Bynens](http://mathiasbynens.be/) |

## Extra Thanks to those who have contributed to Mathias' original dotfiles

* @ptb and [his _OS X Lion Setup_ repository](https://github.com/ptb/Mac-OS-X-Lion-Setup)
* [Ben Alman](http://benalman.com/) and his [dotfiles repository](https://github.com/cowboy/dotfiles)
* [Chris Gerke](http://www.randomsquared.com/) and his [tutorial on creating an OS X SOE master image](http://chris-gerke.blogspot.com/2012/04/mac-osx-soe-master-image-day-7.html) + [_Insta_ repository](https://github.com/cgerke/Insta)
* [Cãtãlin Mariş](https://github.com/alrra) and his [dotfiles repository](https://github.com/alrra/dotfiles)
* [Gianni Chiappetta](http://gf3.ca/) for sharing his [amazing collection of dotfiles](https://github.com/gf3/dotfiles)
* [Jan Moesen](http://jan.moesen.nu/) and his [ancient `.bash_profile`](https://gist.github.com/1156154) + [shiny _tilde_ repository](https://github.com/janmoesen/tilde)
* [Lauri ‘Lri’ Ranta](http://lri.me/) for sharing [loads of hidden preferences](http://osxnotes.net/defaults.html)
* [Matijs Brinkhuis](http://hotfusion.nl/) and his [dotfiles repository](https://github.com/matijs/dotfiles)
* [Nicolas Gallagher](http://nicolasgallagher.com/) and his [dotfiles repository](https://github.com/necolas/dotfiles)
* [Sindre Sorhus](http://sindresorhus.com/)
* [Tom Ryder](http://blog.sanctum.geek.nz/) and his [dotfiles repository](https://github.com/tejr/dotfiles)
* [Kevin Suttle](http://kevinsuttle.com/) and his [dotfiles repository](https://github.com/kevinSuttle/dotfiles) and [OSXDefaults project](https://github.com/kevinSuttle/OSXDefaults), which aims to provide better documentation for [`~/.osx`](http://mths.be/osx)

* anyone who [contributed a patch](https://github.com/mathiasbynens/dotfiles/contributors) or [made a helpful suggestion](https://github.com/mathiasbynens/dotfiles/issues)

## Overwrites

`bootstrap.sh` rsyncs this repo over `$HOME` and does not symlink. Local edits to managed configs (ghostty, eza, rmpc, fish) are replaced on the next run. Edit them here instead. Machine provisioning should call `NO_PULL=1 ./bootstrap.sh -p`, which skips the prompt and the terminal `reset`.
