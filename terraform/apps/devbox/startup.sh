#!/bin/bash
set -euo pipefail
export PATH=/snap/bin:$PATH

DEV_USER=dev
DEV_UID=2000
DEV_HOME=/home/$DEV_USER
DATA_DISK=/dev/disk/by-id/google-devbox-data
SYSTEM_MARKER=/var/lib/devbox/system-v1
DENO_VERSION=v2.5.6
ZIG_VERSION=0.17.1
KUBECTL_VERSION=v1.36.1
HELM_VERSION=v4.3.3
OCI_CLI_VERSION=3.36.0

mount_data_disk() {
  blkid "$DATA_DISK" >/dev/null || mkfs.ext4 -q -m 0 -L devbox-data "$DATA_DISK"

  grep -q 'LABEL=devbox-data' /etc/fstab || echo 'LABEL=devbox-data /home ext4 defaults,discard,nofail 0 2' >>/etc/fstab

  mountpoint -q /home || mount /home
}

create_dev_user() {
  id "$DEV_USER" >/dev/null 2>&1 && return

  local create_home=--create-home
  [ -d "$DEV_HOME" ] && create_home=--no-create-home

  useradd "$create_home" --uid "$DEV_UID" --shell /bin/bash "$DEV_USER"
  echo "$DEV_USER ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/$DEV_USER
  chmod 440 /etc/sudoers.d/$DEV_USER
}

add_apt_sources() {
  install -m 0755 -d /etc/apt/keyrings

  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" >/etc/apt/sources.list.d/docker.list

  curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor --yes -o /etc/apt/keyrings/google-chrome.gpg
  echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" >/etc/apt/sources.list.d/google-chrome.list

  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli.gpg
  echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main" >/etc/apt/sources.list.d/github-cli.list

  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/nodesource.gpg
  echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" >/etc/apt/sources.list.d/nodesource.list
}

install_system_packages() {
  [ -f "$SYSTEM_MARKER" ] && return

  export DEBIAN_FRONTEND=noninteractive
  apt-get update -q
  apt-get install -yq ca-certificates curl gnupg
  add_apt_sources
  apt-get update -q
  apt-get install -yq \
    build-essential containerd.io dbus-x11 docker-buildx-plugin docker-ce docker-ce-cli \
    docker-compose-plugin fonts-noto fonts-noto-color-emoji gh git google-chrome-stable jq \
    nodejs novnc python3 python3-venv ripgrep tigervnc-standalone-server tigervnc-tools tmux \
    unzip websockify xfce4 xfce4-terminal zip

  mkdir -p "$(dirname "$SYSTEM_MARKER")"
  touch "$SYSTEM_MARKER"
}

configure_docker() {
  mkdir -p /etc/docker /home/docker
  echo '{ "data-root": "/home/docker" }' >/etc/docker/daemon.json

  usermod -aG docker "$DEV_USER"
  systemctl restart docker
}

configure_git() {
  git config --system url."https://github.com/".insteadOf git@github.com:
  git config --system credential.https://github.com.helper '!gh auth git-credential'
}

write_login_profile() {
  cat >/etc/profile.d/devbox.sh <<'PROFILE'
if [ "$(id -un)" = dev ] && [ -z "${DEVBOX_PROFILE:-}" ]; then
  export DEVBOX_PROFILE=1
  export PATH="$HOME/.local/bin:$HOME/.deno/bin:$HOME/.cargo/bin:$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.local/zig:$PATH"
  export DOTNET_ROOT="$HOME/.dotnet"
  export SDKMAN_DIR="$HOME/.sdkman"
  [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ] && . "$SDKMAN_DIR/bin/sdkman-init.sh"
  [ -s "$HOME/.claude/.credentials.json" ] || export CLAUDE_CODE_OAUTH_TOKEN="$(gcloud secrets versions access latest --secret=devbox-claude-token 2>/dev/null)"
  export GH_TOKEN="$(gcloud secrets versions access latest --secret=devbox-github-token 2>/dev/null)"
  export OCI_CLI_CONFIG_FILE=/dev/shm/devbox-oci/config
  if [ ! -s "$OCI_CLI_CONFIG_FILE" ]; then
    (
      umask 077
      mkdir -p /dev/shm/devbox-oci
      gcloud secrets versions access latest --secret=devbox-oci-api-key >/dev/shm/devbox-oci/oci_api_key.pem 2>/dev/null
      gcloud secrets versions access latest --secret=devbox-oci-config >"$OCI_CLI_CONFIG_FILE" 2>/dev/null
    )
  fi
  export DOCKER_CONFIG=/dev/shm/devbox-docker
  if [ ! -s "$DOCKER_CONFIG/config.json" ]; then
    (
      umask 077
      mkdir -p "$DOCKER_CONFIG"
      gcloud secrets versions access latest --secret=devbox-docker-config >"$DOCKER_CONFIG/config.json" 2>/dev/null
    )
  fi
fi
PROFILE
  grep -q 'profile.d/devbox.sh' /etc/bash.bashrc || echo '[ -r /etc/profile.d/devbox.sh ] && . /etc/profile.d/devbox.sh' >>/etc/bash.bashrc
}

write_desktop_units() {
  cat >/usr/local/bin/devbox-vnc-password <<'SCRIPT'
#!/bin/bash
set -euo pipefail
export PATH=/snap/bin:$PATH
export CLOUDSDK_CONFIG=/root/.config/gcloud
install -d -m 0700 -o dev -g dev /run/devbox
gcloud secrets versions access latest --secret=devbox-vnc-password | vncpasswd -f >/run/devbox/vncpasswd
chown dev:dev /run/devbox/vncpasswd
chmod 600 /run/devbox/vncpasswd
SCRIPT
  chmod 755 /usr/local/bin/devbox-vnc-password

  install -d -o "$DEV_USER" -g "$DEV_USER" "$DEV_HOME/.vnc"
  cat >"$DEV_HOME/.vnc/xstartup" <<'XSTARTUP'
#!/bin/sh
unset SESSION_MANAGER DBUS_SESSION_BUS_ADDRESS
exec startxfce4
XSTARTUP
  chown "$DEV_USER:$DEV_USER" "$DEV_HOME/.vnc/xstartup"
  chmod 755 "$DEV_HOME/.vnc/xstartup"

  cat >/etc/systemd/system/devbox-vnc.service <<'UNIT'
[Unit]
Description=Dev box desktop on VNC display :1
After=network-online.target
Wants=network-online.target

[Service]
ExecStartPre=+/usr/local/bin/devbox-vnc-password
ExecStart=/usr/bin/vncserver :1 -fg -localhost yes -geometry 1920x1080 -depth 24 -SecurityTypes VncAuth -PasswordFile /run/devbox/vncpasswd
ExecStop=/usr/bin/vncserver -kill :1
Restart=on-failure
RestartSec=30
User=dev

[Install]
WantedBy=multi-user.target
UNIT

  cat >/etc/systemd/system/devbox-novnc.service <<'UNIT'
[Unit]
Description=noVNC web client for the dev box desktop
After=devbox-vnc.service
Requires=devbox-vnc.service

[Service]
ExecStart=/usr/bin/websockify --web /usr/share/novnc 6080 localhost:5901
Restart=on-failure
User=dev

[Install]
WantedBy=multi-user.target
UNIT

  systemctl daemon-reload
  systemctl enable devbox-vnc.service devbox-novnc.service
  systemctl restart devbox-vnc.service devbox-novnc.service || true
}

install_user_toolchains() {
  sudo -iu "$DEV_USER" bash -s -- "$DENO_VERSION" "$ZIG_VERSION" "$KUBECTL_VERSION" "$HELM_VERSION" "$OCI_CLI_VERSION" <<'TOOLCHAINS'
set -euo pipefail
deno_version=$1
zig_version=$2
kubectl_version=$3
helm_version=$4
oci_cli_version=$5

[ -x "$HOME/.deno/bin/deno" ] || curl -fsSL https://deno.land/install.sh | sh -s -- -y "$deno_version"

[ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash

[ -x "$HOME/.cargo/bin/rustup" ] || curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path

[ -x "$HOME/.dotnet/dotnet" ] || curl -fsSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel LTS --install-dir "$HOME/.dotnet"

if [ ! -d "$HOME/.sdkman" ]; then
  curl -fsSL "https://get.sdkman.io?rcupdate=false" | bash
  sed -i 's/^sdkman_auto_answer=.*/sdkman_auto_answer=true/' "$HOME/.sdkman/etc/config"
fi
set +u
. "$HOME/.sdkman/bin/sdkman-init.sh"
ls "$HOME/.sdkman/candidates/java" 2>/dev/null | grep -q '^21\.' || sdk install java "$(sdk list java | awk -F'|' '{gsub(/ /, "", $4)} $4 ~ /^21\..*-tem$/ {print $4}' | sort -V | tail -1)"
[ -d "$HOME/.sdkman/candidates/maven/current" ] || sdk install maven
set -u

if [ ! -x "$HOME/.local/zig/zig" ]; then
  mkdir -p "$HOME/.local/zig"
  curl -fsSL "https://ziglang.org/download/$zig_version/zig-x86_64-linux-$zig_version.tar.xz" | tar -xJ --strip-components=1 -C "$HOME/.local/zig"
fi
mkdir -p "$HOME/.local/bin"

if [ ! -x "$HOME/.local/bin/kubectl" ]; then
  workdir=$(mktemp -d)
  curl -fsSL -o "$workdir/kubectl" "https://dl.k8s.io/release/$kubectl_version/bin/linux/amd64/kubectl"
  echo "$(curl -fsSL "https://dl.k8s.io/release/$kubectl_version/bin/linux/amd64/kubectl.sha256")  $workdir/kubectl" | sha256sum -c -
  install -m 755 "$workdir/kubectl" "$HOME/.local/bin/kubectl"
  rm -rf "$workdir"
fi

if [ ! -x "$HOME/.local/bin/helm" ]; then
  workdir=$(mktemp -d)
  curl -fsSL -o "$workdir/helm.tar.gz" "https://get.helm.sh/helm-$helm_version-linux-amd64.tar.gz"
  echo "$(curl -fsSL "https://get.helm.sh/helm-$helm_version-linux-amd64.tar.gz.sha256sum" | cut -d' ' -f1)  $workdir/helm.tar.gz" | sha256sum -c -
  tar -xzf "$workdir/helm.tar.gz" -C "$workdir" linux-amd64/helm
  install -m 755 "$workdir/linux-amd64/helm" "$HOME/.local/bin/helm"
  rm -rf "$workdir"
fi

if [ ! -x "$HOME/.local/oci-cli/bin/oci" ]; then
  python3 -m venv "$HOME/.local/oci-cli"
  "$HOME/.local/oci-cli/bin/pip" install -q "oci-cli==$oci_cli_version"
fi
ln -sf "$HOME/.local/oci-cli/bin/oci" "$HOME/.local/bin/oci"
TOOLCHAINS
}

mount_data_disk
create_dev_user
install_system_packages
configure_docker
configure_git
write_login_profile
write_desktop_units
install_user_toolchains
