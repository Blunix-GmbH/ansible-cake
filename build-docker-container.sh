#!/bin/bash
#
# Build ansible-cake docker container


# Variables
export DOCKER_BUILDKIT=1


set -e -x


docker login git.blunix.com:5050


# Build from scratch
#docker image rm -f ansible-cake
#docker ps -a --no-trunc | grep ansible-cake | while read line; do
#    id=$(echo $line | awk '{print $1}')
#    docker stop $id
#    docker rm $id
#done
#docker build --progress=plain --file docker/Dockerfile --network host --no-cache --ssh default -t "git.blunix.com:5050/ansible-tools/ansible-cake" .

# Build with cache
docker build --progress=plain --file docker/Dockerfile --network host --ssh default -t "git.blunix.com:5050/ansible-tools/ansible-cake" .

# Create network
docker network ls | grep cakenet 1>/dev/null || docker network create --subnet=10.53.12.0/24 cakenet

# Print how to publish and start
echo "To publish run:"
echo "tag=11.0.0"
echo "docker tag git.blunix.com:5050/ansible-tools/ansible-cake git.blunix.com:5050/ansible-tools/ansible-cake:11.\$tag"
echo "docker push git.blunix.com:5050/ansible-tools/ansible-cake:11.\$tag"
echo "To start run:"
echo "./start-docker-container.sh"
