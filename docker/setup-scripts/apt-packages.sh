#!/bin/bash
#
# Install packages

set -e -x


# No x-server
# echo "Package: x11-common
# Pin: release *
# Pin-Priority: -1
#
# Package: xauth
# Pin: release *
# Pin-Priority: -1
#
# Package: xdg-user-dirs
# Pin: release *
# Pin-Priority: -1" > /etc/apt/preferences



# Setup sources.list
apt-get update
apt-get -y install ca-certificates
cat << EOF > /etc/apt/sources.list
deb https://ftp.debian.org/debian bullseye main
deb-src https://ftp.debian.org/debian bullseye main

deb https://security.debian.org/debian-security bullseye-security main
deb-src https://security.debian.org/debian-security bullseye-security main

deb https://ftp.debian.org/debian bullseye-updates main
deb-src https://ftp.debian.org/debian bullseye-updates main

deb https://ftp.debian.org/debian bullseye-backports main
deb-src https://ftp.debian.org/debian bullseye-backports main
EOF



# Install packages
apt-get update
apt-get -y upgrade
apt-get -y install \
    apt-transport-https \
    autogen \
    age \
    build-essential \
    bind9-host \
    curl \
    dirmngr \
    emacs-nox \
    gcc \
    git \
    gnupg2 \
    gnupg-agent \
    haveged \
    iputils-ping \
    ipcalc \
    locate \
    lsof \
    man \
    nano \
    net-tools \
    nmap \
    python3 \
    python3-dev \
    python3-pip \
    python-setuptools \
    pwgen \
    rename \
    rsync \
    software-properties-common \
    tcpdump \
    tmux \
    tree \
    unattended-upgrades \
    unzip \
    vim-nox \
    virtualenvwrapper \
    wget \
    whois
    #openssh-server \

# Install packages which need preseeded questions
apt-get -o DPkg::Options::="--force-confold" -y install sudo
