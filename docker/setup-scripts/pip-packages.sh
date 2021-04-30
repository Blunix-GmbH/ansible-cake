#!/bin/bash
#
# Setup python pip requirements inside ansible-cake docker container

set -e -x



# Install playbook requirements.txt
chown -R root:ansible /usr/local/src/
mkdir -p /usr/local/src/ansible-roles
chown ansible:ansible /usr/local/src/ansible-roles
su -l ansible -c 'source /usr/share/virtualenvwrapper/virtualenvwrapper.sh; \
    mkvirtualenv -p python3 playbook; \
    pip install -r /usr/local/src/playbook-requirements.txt'
