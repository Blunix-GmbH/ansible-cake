#!/bin/bash
#
# Build ansible-cake docker container


# Variables
export DOCKER_BUILDKIT=1


set -e -x


# Start container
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
    -it "git.blunix.com:5050/ansible-tools/ansible-cake"
