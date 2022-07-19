#!/bin/bash
#
# Setup chromium browser for use with infrastructures common WebUIs



# Install chromium browser and browserpass extension
# Doc & Source: https://github.com/browserpass/
apt-get -y install chromium webext-browserpass


# Setup chromium configuration
mkdir -p /home/ansible/.config
cp -r -v .config/chromium /home/ansible/.config
