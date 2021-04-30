#!/bin/bash
#
# Setup terraform inside ansible-cake docker container

set -e -x


terraform_version=0.13.0

# Install terraform
mkdir -p /usr/local/src/terraform
cd /usr/local/src/terraform
wget https://releases.hashicorp.com/terraform/$terraform_version/terraform_${terraform_version}_linux_amd64.zip
unzip terraform_${terraform_version}_linux_amd64.zip
ln -sf /usr/local/src/terraform/terraform /usr/local/bin/terraform
# terraform ${terraform_version}upgrade
