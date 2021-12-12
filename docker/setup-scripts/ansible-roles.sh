#!/bin/bash
#
# Setup ansible-roles inside ansible-cake docker container

set -e -x



# Download most recent list of Blunix ansible-roles
wget -O /usr/local/src/ansible-requirements.yml https://git.blunix.com/ansible-playbooks/requirements.yml/-/raw/master/requirements.yml

su -l ansible -c 'source /home/ansible/.virtualenvs/playbook/bin/activate; \
    ansible-galaxy install --role-file /usr/local/src/ansible-requirements.yml --roles-path /usr/local/src/ansible-roles --ignore-errors'
