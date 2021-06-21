#!/bin/bash
#
# Install packages

set -e -x



# Install packages
echo "deb http://ftp.de.debian.org/debian/ testing main\ndeb http://ftp.de.debian.org/debian/ testing-updates main\ndeb http://security.debian.org/ testing-security main" > /etc/apt/sources.list
apt-get update
apt-get -y upgrade
apt-get -y install \
    apt-transport-https \
    autogen \
    build-essential \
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
    pass \
    python3 \
    python3-dev \
    python3-pip \
    python-setuptools \
    rsync \
    software-properties-common \
    tcpdump \
    tmux \
    unattended-upgrades \
    unzip \
    vim \
    virtualenvwrapper \
    wget \
    whois
    #openssh-server \

apt-get -o DPkg::Options::="--force-confold" -y install sudo
