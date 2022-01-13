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

# OSX fixes for ssh and gpg agent sockets
# https://github.com/drud/ddev/blob/master/containers/ddev-ssh-agent/files/entry.sh#L42
if [[ "$osx" == "true" ]]; then
   sudo apt-get -y install socat

   mkdir -p /tmp/.ssh-agent
   chmod 777 /tmp/.ssh-agent
   rm -f /tmp/.ssh-agent/socket /tmp/.ssh-agent/proxy-socket
   socat UNIX-LISTEN:/tmp/.ssh-agent/proxy-socket,perm=0666,fork UNIX-CONNECT:/tmp/.ssh-agent/socket &
   exec /usr/bin/ssh-agent -a /tmp/.ssh-agent/socket -d &
   sudo ln -s /tmp/.ssh-agent/socket /ssh-agent

   mkdir -p /tmp/.gpg-agent
   socat UNIX-LISTEN:$HOME/.gnupg/S.gpg-agent.extra,perm=0666,fork UNIX-CONNECT:home/ansible/.gnupg/S.gpg-agent &
fi

# Run cake
sudo -u ansible /usr/local/bin/cake
