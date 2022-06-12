#!/bin/bash
#
# Setup dynamic inventory password-store inside ansible-cake docker container

set -e -x



# Setup ssh known_hosts for git clone
mkdir -m 700 /root/.ssh
touch -m 600 /root/.ssh/known_hosts
ssh-keyscan git.blunix.com > /root/.ssh/known_hosts

# Setup pass dynamic inventory
git clone https://git.blunix.com/ansible-inventories/inventory-password-store.git /usr/local/src/inventory-password-store
chown -R ansible:ansible /usr/local/src/inventory-password-store
mv -v /usr/local/src/inventory-password-store/compile-passwords.py /usr/local/bin/compile-passwords.py
