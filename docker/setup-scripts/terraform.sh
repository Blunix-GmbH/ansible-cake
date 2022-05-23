#!/bin/bash
#
# Setup terraform inside ansible-cake docker container

set -e -x



# Variables
terraform_versions=(0.13.0 1.2.0)
terraform_default_version=0.13.0


# Install terraform versions
for terraform_version in ${terraform_versions[@]}; do
    mkdir -p /usr/local/src/terraform/${terraform_version}
    cd /usr/local/src/terraform/${terraform_version}
    wget https://releases.hashicorp.com/terraform/$terraform_version/terraform_${terraform_version}_linux_amd64.zip
    unzip terraform_${terraform_version}_linux_amd64.zip
    ln -sf /usr/local/src/terraform/${terraform_version}/terraform /usr/local/bin/terraform_${terraform_version}
done


# Set default terraform version
ln -sf /usr/local/bin/terraform_${terraform_default_version} /usr/local/bin/terraform
