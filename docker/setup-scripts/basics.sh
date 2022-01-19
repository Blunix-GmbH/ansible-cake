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
    echo "cd /home/ansible/playbook" >> $homedir/.bashrc
    echo 'source "$HOME/.cargo/env"' >> $homedir/.bashrc
    echo 'source "$HOME/.virtualenvs/playbook/bin/activate"' >> $homedir/.bashrc
    echo "source /etc/bash_completion.d/git-prompt" >> $homedir/.bashrc
    echo "export GIT_PS1_SHOWCOLORHINTS=1" >> $homedir/.bashrc
    echo "export GIT_PS1_SHOWDIRTYSTATE=1" >> $homedir/.bashrc
    if [[ "$homedir" == "/root" ]]; then
        echo 'PS1="\[$(tput bold)\]\[\033[38;5;39m\]\u\[$(tput sgr0)\]\[\033[38;5;15m\]@\[\033[38;5;82m\]cake\[$(tput sgr0)\] \[\033[38;5;226m\]\w\[$(tput sgr0)\]\[\033[38;5;15m\] \\$ \[$(tput sgr0)\]"' >> $homedir/.bashrc
    elif [[ "$homedir" == "/home/ansible" ]]; then
        echo 'PS1="\e[92mc\e[93ma\e[91mk\e[94me\e[0m $(__git_ps1 %s) "' >> $homedir/.bashrc
    fi
done
