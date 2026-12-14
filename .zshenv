#!/bin/sh
# `npm install -g` path is set with npm config get/set prefix
export PATH=$HOME/bin:$HOME/.local/bin:$HOME/.moon/bin:$HOME/.npm-packages/bin:$HOME/.cargo/bin:$HOME/.opencode/bin:$PATH:/sbin:$HOME/go/bin:$HOME/.config/emacs/bin:$HOME/.emacs.d/bin:/usr/local/bin:/opt/homebrew/bin:$HOME/.babashka/bbin/bin:$HOME/.lmstudio/bin
export GOPATH=$HOME/go
export GOMAXPROCS=8
export GOFLAGS='-p=6'
if [ -e /Users/ben/.nix-profile/etc/profile.d/nix.sh ]; then . /Users/ben/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer
export ASPELL_CONF="dict-dir $HOME/.nix-profile/lib/aspell"
# this gets clobbered by some display manager nix setting?
export XDG_DATA_DIRS=$HOME/.local/share/applications:$XDG_DATA_DIRS
export EDITOR="nvim"
export OLLAMA_API_BASE="http://127.0.0.1:11434"
if [ -e "$HOME/.cargo/env" ]; then . "$HOME/.cargo/env"; fi
export LANG="en_GB.UTF-8"

export OLLAMA_CONTEXT_LENGTH=32768
export OLLAMA_FLASH_ATTENTION=true
export OLLAMA_KV_CACHE_TYPE=q4_0 

# Only set AWS profile if it exists
if grep -q '\[profile tower\.dev-staging\]' ~/.aws/config 2>/dev/null; then
  export AWS_DEFAULT_PROFILE="tower.dev-staging"
fi

# Shared provider cache so each tofu/terraform init symlinks instead of copying
export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
export TG_PROVIDER_CACHE=1
export TG_PROVIDER_CACHE_DIR="$TF_PLUGIN_CACHE_DIR"
