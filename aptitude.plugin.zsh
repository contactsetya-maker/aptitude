# =============================================================================
# aptitude.plugin.zsh
# Antidote-compatible Aptitude helpers for Zsh
#
# Antidote: git clone https://github.com/contactsetya-maker/aptitude/aptitude.plugin.zsh
#
# Then in ~/.zsh_plugins.txt:
#   <user>/aptitude.plugin.zsh
# =============================================================================

# Guard against loading twice.
(( $+functions[ap-install] )) && return 0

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
# Package helpers
# -----------------------------------------------------------------------------

ap-install() {
    (( $# )) || {
        print -u2 "usage: ap-install <package> [...]"
        return 1
    }

    "$APTITUDE_SUDO" aptitude install "$@"
}

ap-remove() {
    (( $# )) || {
        print -u2 "usage: ap-remove <package> [...]"
        return 1
    }

    "$APTITUDE_SUDO" aptitude remove "$@"
}

ap-purge() {
    (( $# )) || {
        print -u2 "usage: ap-purge <package> [...]"
        return 1
    }

    "$APTITUDE_SUDO" aptitude purge "$@"
}

ap-search() {
    (( $# )) || {
        print -u2 "usage: ap-search <pattern>"
        return 1
    }

    aptitude search "$@"
}

ap-show() {
    (( $# )) || {
        print -u2 "usage: ap-show <package> [...]"
        return 1
    }

    aptitude show "$@"
}

# -----------------------------------------------------------------------------
# System maintenance
# -----------------------------------------------------------------------------

ap-update() {
    "$APTITUDE_SUDO" aptitude update
}

ap-upgrade() {
    "$APTITUDE_SUDO" aptitude safe-upgrade "$@"
}

ap-full-upgrade() {
    "$APTITUDE_SUDO" aptitude full-upgrade "$@"
}

ap-refresh() {
    ap-update || return
    ap-upgrade "$@"
}

ap-maintain() {
    ap-update || return
    ap-upgrade || return
    ap-autoremove || return
    ap-autoclean
}

ap-autoremove() {
    "$APTITUDE_SUDO" aptitude autoremove "$@"
}

ap-clean() {
    "$APTITUDE_SUDO" aptitude clean
}

ap-autoclean() {
    "$APTITUDE_SUDO" aptitude autoclean
}

# -----------------------------------------------------------------------------
# Package lists
# -----------------------------------------------------------------------------

ap-installed() {
    aptitude search '~i'
}

ap-upgradable() {
    aptitude search '~U'
}

ap-manual() {
    aptitude search '!~M'
}

ap-auto() {
    aptitude search '~M'
}

# -----------------------------------------------------------------------------
# Dependency helpers
# -----------------------------------------------------------------------------

ap-why() {
    (( $# )) || {
        print -u2 "usage: ap-why <package>"
        return 1
    }

    aptitude why "$@"
}

ap-why-not() {
    (( $# )) || {
        print -u2 "usage: ap-why-not <package>"
        return 1
    }

    aptitude why-not "$@"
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
        aptitude search '~i' 2>/dev/null |
            sed -n 's/^i  \([^ ]*\).*/\1/p' |
            fzf --prompt='Package> '
    )" || return

    [[ -n "$package" ]] || return

    aptitude show "$package"
}

# -----------------------------------------------------------------------------
# Completion
# -----------------------------------------------------------------------------

if (( $+commands[aptitude] )); then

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
            return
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
  apf       full-upgrade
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