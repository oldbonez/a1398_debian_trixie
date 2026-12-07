#!/usr/bin/env bash

set -euo pipefail

sudo apt update

sudo apt install -y \
    build-essential \
    procps \
    file \
    git \
    curl \
    wget \
    gcc \
    g++ \
    make \
    pkg-config \
    zfsutils-linux \
    zfs-zed \
    smartmontools \
    nvme-cli \
    firmware-linux \
    linux-headers-$(uname -r) \
    zsh \
    openssh-client \
    openssh-server \
    ca-certificates \
    gnupg \
    unzip \
    zip

echo "=== Checking Homebrew ==="
command -v brew >/dev/null 2>&1 || {
    echo "ERROR: Homebrew is not installed."
    exit 1
}

echo "=== Updating Homebrew ==="
brew update

echo "=== Configuring taps ==="
brew tap hashicorp/tap

# Required by some Linuxbrew installations for third-party taps
brew trust hashicorp/tap || true

packages=(
  act
  actionlint
  awscli
  bat
  checkov
  dive
  eza
  fd
  fzf
  gh
  github-release
  gitlab-runner
  glab
  grype
  helm
  htop
  jq
  k9s
  kubernetes-cli
  pyenv
  pyenv-virtualenv
  rbenv
  ripgrep
  syft
  tmux
  tree
  uv
  watch
  yamllint
  ykman
  yq
  zsh-completions

  # HashiCorp
  consul
  packer
  terraform
  vault

  # Was a macOS cask in Brewfile, but works as a formula on Linux
  vagrant

  # Equivalent of the gcloud-cli cask
  google-cloud-sdk
  meld
  nmap
)

failed=()

for pkg in "${packages[@]}"; do
    if brew list --formula "$pkg" >/dev/null 2>&1; then
        echo "[SKIP] $pkg already installed"
        continue
    fi

    echo "[INSTALL] $pkg"

    if ! brew install "$pkg"; then
        echo "[FAILED] $pkg"
        failed+=("$pkg")
    fi
done

echo
echo "============================"
echo "Installation finished."
echo "============================"

if [ ${#failed[@]} -eq 0 ]; then
    echo "All packages installed successfully."
else
    echo
    echo "Failed packages:"
    printf ' - %s\n' "${failed[@]}"
    exit 1
fi
