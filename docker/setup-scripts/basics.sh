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
cat << EOF >> /root/.bashrc
PS1="\[\$(tput bold)\]\[\033[38;5;39m\]\u\[\$(tput sgr0)\]\[\033[38;5;15m\]@\[\033[38;5;82m\]cake\[\$(tput sgr0)\] \[\033[38;5;226m\]\w\[\$(tput sgr0)\]\[\033[38;5;15m\] \\\$ \[\$(tput sgr0)\]"
EOF

cat << EOF >> /home/ansible/.bashrc
cd /home/ansible/playbook
source "/home/ansible/.cargo/env"
source "/home/ansible/.virtualenvs/playbook/bin/activate"
source /etc/bash_completion.d/git-prompt
export GIT_PS1_SHOWCOLORHINTS=1
export GIT_PS1_SHOWDIRTYSTATE=1
PS1="\e[92mc\e[93ma\e[91mk\e[94me\e[0m \$(__git_ps1 %s) "

promptFunc() {
    branch=\$(git branch 2>/dev/null | grep '^*' | colrm 1 2)
    if [ ! \$branch ]; then
        PS1="\[\$(tput bold)\]\[\033[38;5;39m\]\u\[\$(tput sgr0)\]\[\033[38;5;15m\]@\[\033[38;5;82m\]cake\[\$(tput sgr0)\] \[\033[38;5;226m\]\w\[\$(tput sgr0)\]\[\033[38;5;15m\] \\\$ \[\$(tput sgr0)\]"
    else
        PS1="\e[92mc\e[93ma\e[91mk\e[94me\e[0m \$(__git_ps1 %s) "
    fi
}

export PROMPT_COMMAND="promptFunc"
EOF
