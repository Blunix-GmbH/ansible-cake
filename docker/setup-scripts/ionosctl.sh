#!/bin/bash
#
# Setup ionosctl https://github.com/ionos-cloud/ionosctl

set -e -x


cd /tmp
curl -sL https://github.com/ionos-cloud/ionosctl/releases/download/v6.9.6/ionosctl-6.9.6-linux-amd64.tar.gz | tar -xzv
rm -rf docs README.md LICENSE CHANGELOG.md
sudo mv ionosctl /usr/local/bin/
sudo chown root:root /usr/local/bin/ionosctl
sudo chmod 755 /usr/local/bin/ionosctl
cd -
