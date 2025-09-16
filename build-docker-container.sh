#!/bin/bash
#
# Build ansible-cake docker container


# Variables
export DOCKER_BUILDKIT=1


set -e -x




# Build from scratch
if [[ "$1" == "-s" ]]; then
    docker image rm -f ansible-cake
    docker ps -a --no-trunc | grep ansible-cake | while read line; do
        id=$(echo $line | awk '{print $1}')
        docker stop $id
        docker rm $id
    done
    docker build --platform=linux/amd64 --progress=plain --file docker/Dockerfile --network host --no-cache --ssh default -t "git.blunix.com:5050/ansible-tools/ansible-cake" .

# Build with cache
else
    docker build --platform=linux/amd64 --progress=plain --file docker/Dockerfile --network host --ssh default -t "git.blunix.com:5050/ansible-tools/ansible-cake" .

fi

# Build with cache from speciifc point (ARG BUILD_FROM_HERE in docker/Dockerfile)
#docker build --build-arg BUILD_FROM_HERE=$(date +%s) --progress=plain --file docker/Dockerfile --network host --ssh default -t "git.blunix.com:5050/ansible-tools/ansible-cake" .


# Print how to publish
cat << EOF
# To publish run:

docker login git.blunix.com:5050
tag=11.0.1
# push to git.blunix.com
docker tag  git.blunix.com:5050/ansible-tools/ansible-cake git.blunix.com:5050/ansible-tools/ansible-cake:\$tag
while true; do
    docker push git.blunix.com:5050/ansible-tools/ansible-cake:\$tag && break
done
# push to dockerhub
docker tag  git.blunix.com:5050/ansible-tools/ansible-cake blunixgmbh/ansible-cake:\$tag
while true; do
    docker push blunixgmbh/ansible-cake:\$tag && break
done



EOF
