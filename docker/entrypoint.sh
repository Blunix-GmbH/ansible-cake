#!/bin/bash
#
# Entrypoint script

set -x



# re-set ansible users uid / gid to the workstation users uid / gid and chown -R /home/ansible
# has to be specified using `docker run --env`
WORKSTATION_USER_ID=${LOCAL_UID:-1000}
WORKSTATION_GROUP_ID=${LOCAL_GID:-1000}
echo $WORKSTATION_USER_ID
echo $WORKSTATION_GROUP_ID
if [[ "$WORKSTATION_USER_ID" != "1000" ]] && [[ "$WORKSTATION_GROUP_ID" != "1000" ]]; then
    echo  "
Your workstations user ID is not \"1000\" but \"$WORKSTATION_USER_ID\". However the \"ansible\" linux users ID in this container is 1000 by default.
When mounting the playbook from the workstation into the container, docker does not provide an option to map the uid/gid of the mounted directories. Because of this, the ansible linux user in the container would be unable to access the files in the playbook.
The only solution is to change the uid/gid of the ansible user to match the uid/gid of your workstation user during the entrypoint script. This includes a chown and usermod, which may take a few minutes.
Please include this problem next time you complain about docker.
Thank you for your patience.
"
    sudo groupmod -g $WORKSTATION_GROUP_ID ansible
    # chown is run first because usermod -u will run a chown itself and this would look like the docker run "hangs"
    sudo chown -R $WORKSTATION_USER_ID:$WORKSTATION_GROUP_ID /usr/local/src
    sudo usermod -u $WORKSTATION_USER_ID -g $WORKSTATION_GROUP_ID ansible
fi

# Link dynamic inventory password-store
rm -f /home/ansible/playbook/inventory/dynamic/password-store
sudo -u ansible ln -v -s /usr/local/src/inventory-password-store /home/ansible/playbook/inventory/dynamic/password-store

# Link .imported_roles
rm -f /home/ansible/playbook/.imported_roles
sudo -u ansible ln -v -s /usr/local/src/ansible-roles /home/ansible/playbook/.imported_roles

# Copy git hooks
sudo -u ansible mkdir -v -p /home/ansible/playbook/.git/hooks/
sudo -u ansible cp -f -v /usr/local/src/ansible-cake/scripts/git-hook-pre-commit /home/ansible/playbook/.git/hooks/pre-commit
sudo -u ansible cp -f -v /usr/local/src/ansible-cake/scripts/git-hook-post-pull /home/ansible/playbook/.git/hooks/post-pull
sudo chown -v ansible:ansible /home/ansible/playbook/.git/hooks/pre-commit
sudo chown -v ansible:ansible /home/ansible/playbook/.git/hooks/post-pull

# Fix hostname lookup
echo '127.0.0.1 ansible' | sudo tee -a /etc/hosts

# OSX fixes for ssh and gpg agent sockets
# https://github.com/drud/ddev/blob/master/containers/ddev-ssh-agent/files/entry.sh#L42
if [[ "$osx" == "true" ]]; then
   sudo apt-get -y install socat

   sudo -u ansible mkdir -p /tmp/.ssh-agent
   chmod 777 /tmp/.ssh-agent
   chown -R ansible:ansible /tmp/.ssh-agent
   rm -f /tmp/.ssh-agent/socket /tmp/.ssh-agent/proxy-socket
   sudo -u ansible socat UNIX-LISTEN:/tmp/.ssh-agent/proxy-socket,perm=0666,fork UNIX-CONNECT:/tmp/.ssh-agent/socket &
   sudo -u ansible /bin/bash -c "exec /usr/bin/ssh-agent -a /tmp/.ssh-agent/socket -d &"
   sudo ln -s /tmp/.ssh-agent/socket /ssh-agent

   sudo -u ansible mkdir -p /tmp/.gpg-agent
#   sudo -u ansible socat UNIX-LISTEN:$HOME/.gnupg/S.gpg-agent.extra,perm=0666,fork UNIX-CONNECT:/home/ansible/.gnupg/S.gpg-agent &
   sudo -u ansible socat UNIX-LISTEN:/home/ansible/.gnupg/S.gpg-agent.extra,perm=0666,fork UNIX-CONNECT:/home/ansible/.gnupg/S.gpg-agent &
fi

# Install custom pip packages
test -f /home/ansible/playbook/requirements.txt && \
    sudo su -l ansible -c "source /home/ansible/.virtualenvs/playbook/bin/activate 1>/dev/null; pip3 install -r /home/ansible/playbook/requirements.txt"

# Install custom ansible roles
test -f /home/ansible/playbook/requirements.yml && \
    sudo su -l ansible -c "source /home/ansible/.virtualenvs/playbook/bin/activate; \
        ansible-galaxy install --role-file /home/ansible/playbook/requirements.yml --roles-path /usr/local/src/ansible-roles --ignore-errors"

# Run cake
su -l ansible -c "cd /home/ansible/playbook; /usr/local/bin/cake"
