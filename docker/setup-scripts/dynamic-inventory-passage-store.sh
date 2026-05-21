#!/bin/bash
#
# Setup dynamic inventory passage-store inside ansible-cake docker container

set -e -x



# Setup ssh known_hosts for git clone
mkdir -p -m 700 /root/.ssh
touch -m 600 /root/.ssh/known_hosts
ssh-keyscan git.blunix.com > /root/.ssh/known_hosts

# Setup passage dynamic inventory
git clone https://github.com/Blunix-GmbH/ansible-dynamic-inventory-passage-store.git /usr/local/src/inventory-passage-store
chown -R ansible:ansible /usr/local/src/inventory-passage-store
