#!/bin/bash
#
# Setup basics inside ansible-cake docker container

set -e -x



# Create ansible user and add to sudo group
apt-get update
apt-get -y install adduser
adduser \
    --shell /bin/bash \
    --gecos "Ansible user" \
    --home /home/ansible \
    --disabled-password \
   ansible
usermod -aG sudo ansible
usermod -aG audio ansible
echo '%sudo ALL = (ALL) NOPASSWD: ALL' >> /etc/sudoers
echo 'root ALL = (ALL) NOPASSWD: ALL' >> /etc/sudoers



# Setup nice colors for bash
cat << EOF >> /root/.bashrc
PS1="\[\$(tput bold)\]\[\033[38;5;39m\]\u\[\$(tput sgr0)\]\[\033[38;5;15m\]@\[\033[38;5;82m\]cake\[\$(tput sgr0)\] \[\033[38;5;226m\]\w\[\$(tput sgr0)\]\[\033[38;5;15m\] \\\$ \[\$(tput sgr0)\]"
export EDITOR=nano
alias nano="nano -$"
EOF

cat << EOF >> /home/ansible/.bashrc
cd /home/ansible/playbook
source "/home/ansible/.virtualenvs/playbook/bin/activate"
source /etc/bash_completion.d/git-prompt
source /etc/bash_completion.d/cake-prompt
source /usr/share/bash-completion/completions/passage
export GIT_PS1_SHOWCOLORHINTS=1
export GIT_PS1_SHOWDIRTYSTATE=1

prompt_function() {
    branch=\$(git branch 2>/dev/null | grep '^*' | colrm 1 2)
    current_directory=\$(pwd)
    if [ \$branch ] && [[ "\$current_directory" == "/home/ansible/playbook" ]]; then
        PS1="\e[92mC\e[93mA\e[91mK\e[94mE\e[0m \$(__git_ps1 %s) "
    elif [ \$branch ] && [[ "\$current_directory" != "/home/ansible/playbook" ]]; then
        PS1="\e[92mC\e[93mA\e[91mK\e[94mE\e[0m \[\033[38;5;226m\]\w\e[0m \$(__git_ps1 %s) "
    else
        PS1="\e[92mC\e[93mA\e[91mK\e[94mE\e[0m \[\033[38;5;226m\]\w\[\$(tput sgr0)\]\[\033[38;5;15m\] \\$ \[\$(tput sgr0)\]"
    fi
}

export PROMPT_COMMAND="prompt_function"
EOF



# Setup cake bash completion
chown -v root:root /etc/bash_completion.d/cake-prompt
chmod -v 644 /etc/bash_completion.d/cake-prompt
