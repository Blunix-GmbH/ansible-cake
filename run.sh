#!/bin/bash
#
# Spawn docker container for ansible-cake


set -e -x



# Build container
export DOCKER_BUILDKIT=1
if [[ "$@" == "-f" ]]; then

    # Cleanup old containers
    docker ps -a --no-trunc | grep ansible-cake | while read line; do
        id=$(echo $line | awk '{print $1}')
        docker stop $id
        docker rm $id
    done

    # Cleanup old images
    docker image rm -f ansible-cake

    # Build from scratch
    docker build --progress=plain --file ansible-cake/docker/Dockerfile --network host --no-cache --ssh default -t "ansible-cake" .

else

    # Build with cache
    docker build --progress=plain --file ansible-cake/docker/Dockerfile --network host --ssh default -t "ansible-cake" .

fi

# Create network
docker network ls | grep cakenet 1>/dev/null || docker network create --subnet=10.53.12.0/24 cakenet



# Start container
if uname -arm | grep Linux 2>&1 >/dev/null; then
    docker run \
        --hostname ansible-cake \
        --ip 10.53.12.5 \
        --net=cakenet \
        --restart=on-failure:1 \
        --memory=2048m \
        --memory-swap=2048m \
        --shm-size=2048m \
        --cpus=4 \
        --volume $SSH_AUTH_SOCK:/ssh-agent \
        --volume $(gpgconf --list-dirs agent-extra-socket):/home/ansible/.gnupg/S.gpg-agent \
        --volume /run/user/1000/:/run/user/1000/:ro \
        --env SSH_AUTH_SOCK=/ssh-agent \
        --mount src=~/.ssh,target=/home/ansible/.ssh,type=bind \
        --mount src=~/.gnupg,target=/home/ansible/.gnupg,type=bind \
        --mount src=`pwd`,target=/home/ansible/playbook,type=bind \
        --env="DISPLAY=$DISPLAY" \
        --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
        -it ansible-cake
elif uname -arm | grep Darwin 2>&1 >/dev/null; then
    docker run \
        --hostname ansible-cake \
        --ip 10.53.12.5 \
        --net=cakenet \
        --restart=on-failure:1 \
        --memory=2048m \
        --memory-swap=2048m \
        --shm-size=2048m \
        --cpus=4 \
        --env="osx=true" \
        --mount src=`pwd`,target=/home/ansible/playbook,type=bind \
        --mount src=~/.ssh,target=/home/ansible/.ssh,type=bind \
        --volume /tmp/.ssh-agent \
        --mount src=~/.gnupg,target=/home/ansible/.gnupg,type=bind \
        -it ansible-cake
else
    echo "Operating System not supported, aborting!"
fi
