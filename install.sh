#!/bin/bash
#===============================================================================
# api-tools installer
#
# Usage:
#   ./install.sh
#   curl -fsSL https://example.com/install.sh | bash
#===============================================================================
set -euo pipefail

#-------------------------------------------------------------------------------
# Constants
#-------------------------------------------------------------------------------
readonly BIN_DIR="${HOME}/.local/bin"
readonly CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/api-tools"
readonly ENV_FILE="${CONFIG_DIR}/.env"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#-------------------------------------------------------------------------------
# Colors
#-------------------------------------------------------------------------------
RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
CYAN='\e[36m'
RESET='\e[0m'

#-------------------------------------------------------------------------------
# Functions
#-------------------------------------------------------------------------------

info() {
    printf "${CYAN}[INFO]${RESET} %s\n" "$1"
}

success() {
    printf "${GREEN}[OK]${RESET} %s\n" "$1"
}

warn() {
    printf "${YELLOW}[WARN]${RESET} %s\n" "$1"
}

err() {
    printf "${RED}[ERROR]${RESET} %s\n" "$1" >&2
}

prompt() {
    local message="$1"
    local default="${2:-}"
    local result

    if [[ -n "$default" ]]; then
        printf "${CYAN}?${RESET} %s [%s]: " "$message" "$default"
    else
        printf "${CYAN}?${RESET} %s: " "$message"
    fi

    read -r result
    echo "${result:-$default}"
}

prompt_secret() {
    local message="$1"
    local result

    printf "${CYAN}?${RESET} %s: " "$message"
    read -rs result
    echo ""
    echo "$result"
}

check_dependencies() {
    local missing=()

    for cmd in curl jq; do
        if ! command -v "$cmd" &> /dev/null; then
            missing+=("$cmd")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        err "Missing dependencies: ${missing[*]}"
        echo ""
        echo "Install them first:"
        echo "  Mac:    brew install ${missing[*]}"
        echo "  Debian: sudo apt install ${missing[*]}"
        exit 1
    fi

    success "Dependencies OK (curl, jq)"
}

install_scripts() {
    info "Installing scripts to ${BIN_DIR}"

    mkdir -p "$BIN_DIR"

    # Copy scripts
    for script in consult research; do
        if [[ -f "${SCRIPT_DIR}/${script}" ]]; then
            cp "${SCRIPT_DIR}/${script}" "${BIN_DIR}/"
            chmod +x "${BIN_DIR}/${script}"
            success "Installed: ${script}"
        else
            err "Script not found: ${script}"
            exit 1
        fi
    done
}

setup_config() {
    info "Setting up configuration"

    mkdir -p "$CONFIG_DIR"

    if [[ -f "$ENV_FILE" ]]; then
        warn "Config file already exists: ${ENV_FILE}"
        local overwrite
        overwrite=$(prompt "Overwrite? (y/N)" "n")
        if [[ ! "$overwrite" =~ ^[Yy]$ ]]; then
            info "Keeping existing configuration"
            return
        fi
    fi

    echo ""
    echo "Enter your API keys (leave blank to skip):"
    echo ""

    local anthropic_key perplexity_key

    anthropic_key=$(prompt_secret "Anthropic API Key (sk-ant-...)")
    perplexity_key=$(prompt_secret "Perplexity API Key (pplx-...)")

    # Write config
    {
        echo "# API Tools Configuration"
        echo "# Generated: $(date -Iseconds)"
        echo ""
        if [[ -n "$anthropic_key" ]]; then
            echo "ANTHROPIC_API_KEY=\"${anthropic_key}\""
        else
            echo "# ANTHROPIC_API_KEY=\"sk-ant-api03-xxxxx\""
        fi
        if [[ -n "$perplexity_key" ]]; then
            echo "PERPLEXITY_API_KEY=\"${perplexity_key}\""
        else
            echo "# PERPLEXITY_API_KEY=\"pplx-xxxxx\""
        fi
    } > "$ENV_FILE"

    chmod 600 "$ENV_FILE"
    success "Created: ${ENV_FILE} (mode 600)"
}

setup_path() {
    info "Checking PATH"

    if [[ ":$PATH:" == *":${BIN_DIR}:"* ]]; then
        success "PATH already includes ${BIN_DIR}"
        return
    fi

    echo ""
    warn "${BIN_DIR} is not in PATH"
    echo ""
    echo "Add this line to your shell config (~/.bashrc or ~/.zshrc):"
    echo ""
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""

    local shell_config=""
    if [[ -f "${HOME}/.zshrc" ]]; then
        shell_config="${HOME}/.zshrc"
    elif [[ -f "${HOME}/.bashrc" ]]; then
        shell_config="${HOME}/.bashrc"
    fi

    if [[ -n "$shell_config" ]]; then
        local add_path
        add_path=$(prompt "Add to ${shell_config}? (Y/n)" "y")
        if [[ "$add_path" =~ ^[Yy]$ ]]; then
            echo '' >> "$shell_config"
            echo '# API Tools' >> "$shell_config"
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$shell_config"
            success "Added PATH to ${shell_config}"
            warn "Run: source ${shell_config}"
        fi
    fi
}

verify_installation() {
    echo ""
    info "Verifying installation"

    export PATH="${BIN_DIR}:$PATH"

    if command -v consult &> /dev/null; then
        success "consult $(consult --version 2>/dev/null || echo 'installed')"
    else
        err "consult not found"
    fi

    if command -v research &> /dev/null; then
        success "research $(research --version 2>/dev/null || echo 'installed')"
    else
        err "research not found"
    fi
}

print_summary() {
    echo ""
    echo "=========================================="
    printf "${GREEN}Installation complete!${RESET}\n"
    echo "=========================================="
    echo ""
    echo "Files:"
    echo "  Scripts: ${BIN_DIR}/consult, ${BIN_DIR}/research"
    echo "  Config:  ${ENV_FILE}"
    echo ""
    echo "Usage:"
    echo "  consult \"Rustの所有権について説明して\""
    echo "  research \"2024年のKubernetesベストプラクティス\""
    echo ""
    echo "Help:"
    echo "  consult --help"
    echo "  research --help"
    echo ""

    if [[ ! -f "$ENV_FILE" ]] || ! grep -q '^ANTHROPIC_API_KEY=' "$ENV_FILE" 2>/dev/null; then
        warn "Don't forget to set your API keys in ${ENV_FILE}"
    fi
}

#-------------------------------------------------------------------------------
# Main
#-------------------------------------------------------------------------------
main() {
    echo ""
    echo "=========================================="
    echo " API Tools Installer"
    echo "=========================================="
    echo ""

    check_dependencies
    install_scripts
    setup_config
    setup_path
    verify_installation
    print_summary
}

main "$@"
