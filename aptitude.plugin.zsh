# =============================================================================
# aptitude.plugin.zsh
# Antidote-compatible Aptitude helpers for Zsh
#
# Repository:
#   https://github.com/contactsetya-maker/aptitude
#
# ~/.zsh_plugins.txt:
#   contactsetya-maker/aptitude
#
# =============================================================================

# -----------------------------------------------------------------------------
# Guard
# -----------------------------------------------------------------------------

(( ${+_APTITUDE_PLUGIN_LOADED} )) && return 0
typeset -g _APTITUDE_PLUGIN_LOADED=1

# -----------------------------------------------------------------------------
# Requirements
# -----------------------------------------------------------------------------

if (( ! $+commands[aptitude] )); then
    return 0
fi

# -----------------------------------------------------------------------------
# Options
# -----------------------------------------------------------------------------

: ${APTITUDE_SUDO:=sudo}

# -----------------------------------------------------------------------------
# Aliases
# -----------------------------------------------------------------------------

alias ap='aptitude'
alias api='aptitude install'
alias apr='aptitude remove'
alias app='aptitude purge'
alias apu='sudo aptitude update'
alias apug='sudo aptitude update && sudo aptitude safe-upgrade'
alias apf='sudo aptitude full-upgrade'
alias aps='aptitude search'
alias apw='aptitude show'
alias apl='aptitude list'
alias aph='aptitude why'
alias apwn='aptitude why-not'

# -----------------------------------------------------------------------------
# Internal command runner
# -----------------------------------------------------------------------------

_apitude_sudo() {
    if [[ -n "$APTITUDE_SUDO" ]]; then
        command "$APTITUDE_SUDO" aptitude "$@"
    else
        command aptitude "$@"
    fi
}

# -----------------------------------------------------------------------------
# Package helpers
# -----------------------------------------------------------------------------

ap-install() {
    (( $# )) || {
        print -u2 "usage: ap-install <package> [...]"
        return 1
    }

    _apitude_sudo install "$@"
}

ap-remove() {
    (( $# )) || {
        print -u2 "usage: ap-remove <package> [...]"
        return 1
    }

    _apitude_sudo remove "$@"
}

ap-purge() {
    (( $# )) || {
        print -u2 "usage: ap-purge <package> [...]"
        return 1
    }

    _apitude_sudo purge "$@"
}

ap-search() {
    (( $# )) || {
        print -u2 "usage: ap-search <pattern>"
        return 1
    }

    command aptitude search "$@"
}

ap-show() {
    (( $# )) || {
        print -u2 "usage: ap-show <package> [...]"
        return 1
    }

    command aptitude show "$@"
}

# -----------------------------------------------------------------------------
# System maintenance
# -----------------------------------------------------------------------------

ap-update() {
    _apitude_sudo update
}

ap-upgrade() {
    _apitude_sudo safe-upgrade "$@"
}

ap-full-upgrade() {
    _apitude_sudo full-upgrade "$@"
}

ap-refresh() {
    ap-update || return 1
    ap-upgrade "$@"
}

ap-maintain() {
    ap-update || return 1
    ap-upgrade || return 1
    ap-autoremove || return 1
    ap-autoclean
}

ap-autoremove() {
    _apitude_sudo autoremove "$@"
}

ap-clean() {
    _apitude_sudo clean
}

ap-autoclean() {
    _apitude_sudo autoclean
}

# -----------------------------------------------------------------------------
# Package lists
# -----------------------------------------------------------------------------

ap-installed() {
    command aptitude search '~i'
}

ap-upgradable() {
    command aptitude search '~U'
}

ap-manual() {
    command aptitude search '!~M'
}

ap-auto() {
    command aptitude search '~M'
}

# -----------------------------------------------------------------------------
# Dependency helpers
# -----------------------------------------------------------------------------

ap-why() {
    (( $# )) || {
        print -u2 "usage: ap-why <package>"
        return 1
    }

    command aptitude why "$@"
}

ap-why-not() {
    (( $# )) || {
        print -u2 "usage: ap-why-not <package>"
        return 1
    }

    command aptitude why-not "$@"
}

# -----------------------------------------------------------------------------
# Interactive package picker
# -----------------------------------------------------------------------------

ap-pick() {
    (( $+commands[fzf] )) || {
        print -u2 "ap-pick: fzf is required"
        return 1
    }

    local package

    package="$(
        command aptitude search '~i' 2>/dev/null |
            sed -n 's/^i  \([^ ]*\).*/\1/p' |
            fzf --prompt='Package> '
    )" || return 1

    [[ -n "$package" ]] || return 0

    command aptitude show "$package"
}

# -----------------------------------------------------------------------------
# Completion
# -----------------------------------------------------------------------------

if (( $+functions[compdef] )); then

    _aptitude_plugin() {
        local -a commands

        commands=(
            'install:Install packages'
            'remove:Remove packages'
            'purge:Remove packages and configuration'
            'update:Update package lists'
            'safe-upgrade:Upgrade installed packages'
            'full-upgrade:Perform full upgrade'
            'autoremove:Remove unused packages'
            'search:Search for packages'
            'show:Show package information'
            'list:List packages'
            'why:Show why a package is installed'
            'why-not:Show why a package cannot be installed'
            'clean:Remove downloaded package files'
            'autoclean:Remove obsolete package files'
        )

        if (( CURRENT == 2 )); then
            _describe 'aptitude command' commands
            return 0
        fi

        _message 'package name or pattern'
    }

    compdef _aptitude_plugin aptitude

fi

# -----------------------------------------------------------------------------
# Help
# -----------------------------------------------------------------------------

aptitude-help() {
    cat <<'EOF'
Aptitude Zsh Plugin
===================

Aliases
-------
  ap       aptitude
  api      aptitude install
  apr      aptitude remove
  app      aptitude purge
  apu      aptitude update
  apug     update + safe-upgrade
  apf      full-upgrade
  aps      search
  apw      show
  apl      list
  aph      why
  apwn     why-not

Functions
---------
  ap-install <pkg> [...]
  ap-remove <pkg> [...]
  ap-purge <pkg> [...]
  ap-search <pattern>
  ap-show <pkg> [...]
  ap-update
  ap-upgrade
  ap-full-upgrade
  ap-refresh
  ap-maintain
  ap-autoremove
  ap-clean
  ap-autoclean

Package lists
-------------
  ap-installed
  ap-upgradable
  ap-manual
  ap-auto

Dependencies
------------
  ap-why <pkg>
  ap-why-not <pkg>

Interactive
-----------
  ap-pick

Environment
-----------
  APTITUDE_SUDO=sudo

Examples
--------
  api git curl neovim
  aps 'zsh'
  apw neovim
  apu
  apug
  ap-maintain
EOF
}

# -----------------------------------------------------------------------------
# Cleanup
# -----------------------------------------------------------------------------

unset -f _apitude_sudo 2>/dev/null