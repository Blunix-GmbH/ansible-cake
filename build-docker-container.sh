#!/bin/bash
#
# Build ansible-cake docker container

set -e -x



# Variables
cake_tag=13.0.0
export DOCKER_BUILDKIT=1


# Build from scratch (-s)
scratch_arg=""
if [[ "$1" == "-s" ]]; then
    scratch_arg="--no-cache"
    # Cleanup old images
    docker image rm -f ansible-cake
    docker ps -a --no-trunc | grep ansible-cake | while read line; do
        id=$(echo $line | awk '{print $1}')
        docker stop $id
        docker rm $id
    done
fi


# Build image for ARM64
docker build --platform=linux/arm64 --progress=plain --file docker/Dockerfile --network host $scratch_arg --ssh default -t "blunixgmbh/ansible-cake-arm" .
docker tag blunixgmbh/ansible-cake-arm:latest blunixgmbh/ansible-cake-arm:$cake_tag

# Build image for AMD64
#docker build --platform=linux/amd64 --progress=plain --file docker/Dockerfile --network host $scratch_arg --ssh default -t "blunixgmbh/ansible-cake" .
#docker tag blunixgmbh/ansible-cake:latest blunixgmbh/ansible-cake:$cake_tag


# Print how to publish
cat << EOF

# To publish to dockerhub run:
tag=$cake_tag
docker login
while true; do docker push blunixgmbh/ansible-cake:\$cake_tag && break; done
while true; do docker push blunixgmbh/ansible-cake-arm:\$cake_tag && break; done


EOF
