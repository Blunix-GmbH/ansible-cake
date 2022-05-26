#!/bin/bash
#
# Publish to git and docker

set -e -x


# Check arguments
tag=$1
if test -z "$tag"; then
    echo "Give tag as first argument, aborting!"
    exit 1
fi


# Commit and push git
git add -A
git commit
git push
git tag -a "$tag" --force
git push --tags --force

# Build and push docker
./build-docker-container.sh
docker tag git.blunix.com:5050/ansible-tools/ansible-cake git.blunix.com:5050/ansible-tools/ansible-cake:"$tag"
docker push git.blunix.com:5050/ansible-tools/ansible-cake:"$tag"
