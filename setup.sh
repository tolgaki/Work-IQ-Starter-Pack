#!/usr/bin/env bash
# Starter Pack for Work IQ - macOS and Linux launcher.
#
#   ./setup.sh [install|cleanup|tap] [script arguments...]
#
#   ./setup.sh                          # install (InstallWorkIQStarterPack.ps1)
#   ./setup.sh install -Config ~/tenants/contoso.json
#   ./setup.sh cleanup                  # CleanUp.ps1
#   ./setup.sh tap                      # IssueTemporaryAccessPass.ps1
#
# Checks for PowerShell 7.4 or later and offers to install it (Homebrew on macOS, Microsoft's package
# repository on Ubuntu, Debian, RHEL, Fedora and related distributions), then runs the selected script.
# The PowerShell modules the scripts need are installed by the scripts themselves.
set -euo pipefail

MIN_PWSH="7.4.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

command="${1:-install}"
case "$command" in
  install) script="InstallWorkIQStarterPack.ps1"; shift || true ;;
  cleanup) script="CleanUp.ps1"; shift || true ;;
  tap)     script="IssueTemporaryAccessPass.ps1"; shift || true ;;
  -h|--help|help)
    sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
    exit 0 ;;
  -*) script="InstallWorkIQStarterPack.ps1" ;;   # arguments only: install
  *) echo "Unknown command '$command'. Use install, cleanup or tap." >&2; exit 2 ;;
esac

version_ge() { # version_ge A B -> true when A >= B
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]
}

# shellcheck disable=SC2016 # the PowerShell expression is meant for pwsh, not bash
pwsh_version() {
  pwsh -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()' 2>/dev/null | tr -d '\r' | sed 's/-.*//'
}

confirm() {
  local answer
  read -r -p "$1 (yes/no, default: yes) " answer || true
  [[ -z "$answer" || "$answer" =~ ^[Yy]([Ee][Ss])?$ ]]
}

install_pwsh() {
  local os
  os="$(uname -s)"
  if [ "$os" = "Darwin" ]; then
    if ! command -v brew >/dev/null 2>&1; then
      echo "Homebrew was not found. Install PowerShell from https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-macos and run this script again." >&2
      exit 1
    fi
    brew install --cask powershell
    return
  fi

  if [ "$os" != "Linux" ] || [ ! -r /etc/os-release ]; then
    echo "Unsupported system. Install PowerShell 7.4+ from https://learn.microsoft.com/powershell/scripting/install/installing-powershell and run this script again." >&2
    exit 1
  fi

  # shellcheck disable=SC1091
  . /etc/os-release
  local sudo=""
  [ "$(id -u)" -ne 0 ] && sudo="sudo"
  # Match on the distribution's own ID; derivatives fall through to snap or manual installation.
  case " ${ID:-} " in
    " ubuntu "*|" debian "*)
      local deb
      deb="$(mktemp --suffix=.deb)"
      curl -fsSL -o "$deb" "https://packages.microsoft.com/config/${ID}/${VERSION_ID}/packages-microsoft-prod.deb"
      $sudo dpkg -i "$deb"
      rm -f "$deb"
      $sudo apt-get update
      $sudo apt-get install -y powershell
      ;;
    " rhel "*|" fedora "*|" centos "*|" rocky "*|" almalinux "*)
      local major="${VERSION_ID%%.*}"
      local family="rhel"
      [ "${ID}" = "fedora" ] && family="fedora"
      $sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc || true
      curl -fsSL "https://packages.microsoft.com/config/${family}/${major}/prod.repo" | $sudo tee /etc/yum.repos.d/microsoft-prod.repo >/dev/null
      if command -v dnf >/dev/null 2>&1; then $sudo dnf install -y powershell; else $sudo yum install -y powershell; fi
      ;;
    *)
      if command -v snap >/dev/null 2>&1; then
        $sudo snap install powershell --classic
      else
        echo "No supported package manager found. Install PowerShell 7.4+ from https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-linux and run this script again." >&2
        exit 1
      fi
      ;;
  esac
}

current=""
if command -v pwsh >/dev/null 2>&1; then
  current="$(pwsh_version || true)"
fi

if [ -z "$current" ] || ! version_ge "$current" "$MIN_PWSH"; then
  if [ -n "$current" ]; then
    echo "PowerShell $current is installed, but $MIN_PWSH or later is required."
  else
    echo "PowerShell (pwsh) $MIN_PWSH or later is required and was not found."
  fi
  if confirm "Install or upgrade PowerShell now?"; then
    install_pwsh
    hash -r
    current="$(pwsh_version || true)"
    if [ -z "$current" ] || ! version_ge "$current" "$MIN_PWSH"; then
      echo "PowerShell $MIN_PWSH or later is still not available (found: ${current:-none}). Install it manually and run this script again." >&2
      exit 1
    fi
  else
    exit 1
  fi
fi

if [ "$(uname -s)" = "Linux" ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ] && ! command -v wslview >/dev/null 2>&1; then
  echo "Note: no graphical session detected. The scripts sign in through a web browser on this machine." >&2
  echo "      Run them from a desktop session (or WSL with wslview), or see USER-MANUAL.md > Running on macOS and Linux." >&2
fi

echo "Using PowerShell $current."
cd "$SCRIPT_DIR"
exec pwsh -NoProfile -File "$SCRIPT_DIR/$script" "$@"
