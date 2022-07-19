#!/bin/bash
#
# Install golang (Latest version: https://go.dev/dl/)

set -e -x


# Golang version
golang_version="1.18.3"



# Download golang
wget https://golang.org/dl/go${golang_version}.linux-amd64.tar.gz

# Extract golang
tar -zxvf go${golang_version}.linux-amd64.tar.gz -C /usr/local/

# Remove downloaded tar.gz
rm -v go${golang_version}.linux-amd64.tar.gz

# Add go to PATH
echo 'export PATH=${PATH}:/usr/local/go/bin' | tee /etc/profile.d/golang.sh
