#!/bin/bash
#
# Setup gpg-tui (Documentation / Source: https://github.com/orhun/gpg-tui)

set -e -x



# Install rust (https://doc.rust-lang.org/cargo/getting-started/installation.html)
su -l ansible -c "curl https://sh.rustup.rs -sSf | sh -s -- -y"

# Install apt requirements
apt-get -y install libgpgme-dev libx11-dev libxcb-shape0-dev libxcb-xfixes0-dev libxkbcommon-dev git pkg-config

# Git clone gpg-tui
cd /usr/local/src/
git clone https://github.com/orhun/gpg-tui.git
chown -R ansible:ansible /usr/local/src/gpg-tui

# Install gpg-tui with cargo
su -l ansible -c "/home/ansible/.cargo/bin/cargo install --root /home/ansible/.cargo --path /usr/local/src/gpg-tui"
echo "/home/ansible/.cargo/bin/gpg-tui" > /usr/local/bin/gpg-tui
chmod 755 /usr/local/bin/gpg-tui
