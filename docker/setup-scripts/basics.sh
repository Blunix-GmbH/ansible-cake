#!/bin/bash
#
# Setup basics inside ansible-cake docker container

set -e -x


# Create ansible user and add to sudo group
adduser \
    --shell /bin/bash \
    --gecos "Ansible user" \
    --home /home/ansible \
    --disabled-password \
   ansible
usermod -aG sudo ansible
usermod -aG audio ansible
echo '%sudo ALL = (ALL) NOPASSWD: ALL' >> /etc/sudoers


# Setup nice colors for bash
for homedir in /root /home/ansible; do
    echo 'PS1="\[$(tput bold)\]\[\033[38;5;39m\]\u\[$(tput sgr0)\]\[$(tput sgr0)\]\[\033[38;5;15m\]@\[$(tput bold)\]\[$(tput sgr0)\]\[\033[38;5;82m\]cake\[$(tput sgr0)\]\[$(tput sgr0)\]\[\033[38;5;15m\]$(tput sgr0)\]\[$(tput sgr0)\]\[\033[38;5;15m\] \[$(tput bold)\]\[$(tput sgr0)\]\[\033[38;5;226m\]\w\[$(tput sgr0)\]\[$(tput sgr0)\]\[\033[38;5;15m\] \\$ \[$(tput sgr0)\]"' >> $homedir/.bashrc
done
