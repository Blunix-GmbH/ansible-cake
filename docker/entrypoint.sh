#!/bin/bash
#
# Entrypoint script

set -x


# Link dynamic inventory password-store
rm -f /home/ansible/playbook/inventory/dynamic/password-store
sudo -u ansible ln -v -s /usr/local/src/inventory-password-store /home/ansible/playbook/inventory/dynamic/password-store

# Link .imported_roles
rm -f /home/ansible/playbook/.imported_roles
sudo -u ansible ln -v -s /usr/local/src/ansible-roles /home/ansible/playbook/.imported_roles

# Link cake
rm -f /usr/local/bin/cake
sudo ln -v -s /home/ansible/playbook/ansible-cake/ansible-cake /usr/local/bin/cake

# Copy git hooks
sudo -u ansible cp -f -v /home/ansible/playbook/.githooks/* /home/ansible/playbook/.git/hooks/

# Fix hostname lookup
echo '127.0.0.1 ansible' | sudo tee -a /etc/hosts


# Run cake
sudo -u ansible /usr/local/bin/cake
