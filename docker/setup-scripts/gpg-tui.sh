#!/bin/bash
#
# Setup gpg-tui
# https://github.com/orhun/gpg-tui


apt-get -y install libgpgme-dev libx11-dev libxcb-shape0-dev libxcb-xfixes0-dev git
chown -R root:ansible /usr/local/src/
git clone https://github.com/orhun/gpg-tui.git
chown ansible:ansible /usr/local/src/gpg-tui
cd gpg-tui/
su -l ansible -c 'cargo install --root "/home/ansible/.cargo" --path .'
