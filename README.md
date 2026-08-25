Aptitude Zsh Plugin

A small, lightweight Zsh plugin that provides convenient aliases, helper functions, package queries, maintenance commands, and completion for aptitude.

Designed to work with "Antidote" (https://github.com/mattmc3/antidote), but it can also be sourced directly from Zsh.

Features

- Aptitude aliases
- Package installation/removal helpers
- Package searching and information
- System update and upgrade helpers
- Package dependency inspection
- Installed/upgradable package lists
- Optional "fzf" package picker
- Zsh command completion
- Antidote-compatible plugin layout
- No external framework required

Installation

Antidote

Add the repository to "~/.zsh_plugins.txt":

contactsetya-maker/aptitude

Then load your plugins with Antidote.

For example:

source "${ZDOTDIR:-$HOME}/.antidote/antidote.zsh"

antidote load

The repository should contain:

aptitude/
├── aptitude.plugin.zsh
└── README.md

Manual installation

Clone the repository:

git clone https://github.com/contactsetya-maker/aptitude.git \
    ~/.zsh/plugins/aptitude

Then source the plugin from ".zshrc":

source ~/.zsh/plugins/aptitude/aptitude.plugin.zsh

Reload Zsh:

exec zsh

Requirements

Required:

- Zsh
- "aptitude"

Optional:

- "fzf" — required only for "ap-pick"

On Debian/Ubuntu:

sudo apt install aptitude

Aliases

Alias| Command
"ap"| "aptitude"
"api"| "aptitude install"
"apr"| "aptitude remove"
"app"| "aptitude purge"
"apu"| "sudo aptitude update"
"apug"| update + safe upgrade
"apf"| full upgrade
"aps"| search
"apw"| show package information
"apl"| list packages
"aph"| why
"apwn"| why-not

Examples:

api git curl neovim

aps 'zsh'

apw neovim

Package Functions

Install

ap-install git curl neovim

Remove

ap-remove package-name

Purge

ap-purge package-name

Search

ap-search 'shell'

Show information

ap-show neovim

System Maintenance

Update package lists:

ap-update

Perform a safe upgrade:

ap-upgrade

Perform a full upgrade:

ap-full-upgrade

Update and upgrade:

ap-refresh

Run complete maintenance:

ap-maintain

This performs:

aptitude update
aptitude safe-upgrade
aptitude autoremove
aptitude autoclean

Remove unused packages:

ap-autoremove

Clean the package cache:

ap-clean

Remove obsolete package files:

ap-autoclean

Package Lists

List installed packages:

ap-installed

List upgradable packages:

ap-upgradable

List manually installed packages:

ap-manual

List automatically installed packages:

ap-auto

Dependency Information

Find why a package is installed:

ap-why package-name

Find why a package cannot be installed:

ap-why-not package-name

FZF Package Picker

If "fzf" is installed:

ap-pick

This displays installed packages in an interactive selector.

Install "fzf" with:

sudo apt install fzf

Completion

The plugin provides basic Zsh completion for:

aptitude

For example:

aptitude <TAB>

will provide commands such as:

install
remove
purge
update
safe-upgrade
full-upgrade
autoremove
search
show
list
why
why-not
clean
autoclean

Configuration

The plugin supports:

APTITUDE_SUDO

By default:

APTITUDE_SUDO=sudo

You can override it in ".zshrc":

export APTITUDE_SUDO=sudo

For an environment where "aptitude" does not require "sudo":

export APTITUDE_SUDO=

Help

Run:

aptitude-help

This displays the available aliases and functions.

Examples

Install development tools:

api git curl wget neovim

Search for shells:

aps 'shell'

Inspect a package:

apw zsh

Update the system:

apu

Upgrade packages:

apug

Perform maintenance:

ap-maintain

Check why a package exists:

ap-why neovim

Project Structure

aptitude/
├── aptitude.plugin.zsh
└── README.md

License

MIT License.

Copyright (c) 2026 contactsetya-maker