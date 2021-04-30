#!/bin/bash
#
# Finalize ansible-cake docker setup

set -e -x


# Remove ~/.ssh again as it will be mounted from workstation later
rm -r /root/.ssh

# updatedb
updatedb
