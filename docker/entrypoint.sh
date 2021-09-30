#!/bin/bash
#
# Entrypoint script


# Link dynamic inventory password-store
rm -f /home/ansible/playbook/inventory/dynamic/password-store
su -l ansible -c "ln -v -s /usr/local/src/inventory-password-store /home/ansible/playbook/inventory/dynamic/password-store"

# Link .imported_roles
rm -f /home/ansible/playbook/.imported_roles
su -l ansible -c "ln -v -s /usr/local/src/ansible-roles /home/ansible/playbook/.imported_roles"

# Link cake
rm -f /usr/local/bin/cake
ln -v -s /home/ansible/playbook/ansible-cake/ansible-cake /usr/local/bin/cake

# Copy git hooks
su -l ansible -c "cp -f -v /home/ansible/playbook/.githooks/* /home/ansible/playbook/.git/hooks/"

# Fix hostname lookup
echo '127.0.0.1 ansible' >> /etc/hosts


# Run cake
su -l ansible -c cake
