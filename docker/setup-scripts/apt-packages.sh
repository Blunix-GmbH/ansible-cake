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
cat << EOF > /etc/apt/sources.list.d/debian.sources
Types: deb
# https://snapshot.debian.org/archive/debian/20250908T000000Z
URIs: https://deb.debian.org/debian
Suites: trixie trixie-updates
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp

Types: deb
# https://snapshot.debian.org/archive/debian-security/20250908T000000Z
URIs: https://deb.debian.org/debian-security
Suites: trixie-security
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.pgp
EOF



# Install packages
apt-get update
apt-get -y upgrade
apt-get -y install \
    apt-transport-https \
    autogen \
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
    jq \
    locate \
    lsof \
    man \
    nano \
    net-tools \
    nmap \
    age \
    tree \
    python3 \
    python3-dev \
    python3-pip \
    python3-setuptools \
    pwgen \
    rename \
    rsync \
    tcpdump \
    tmux \
    unattended-upgrades \
    unzip \
    vim-nox \
    virtualenvwrapper \
    wget \
    whois
    #openssh-server \

# Install packages which need preseeded questions
apt-get -o DPkg::Options::="--force-confold" -y install sudo
