#!/bin/bash
#
# Spawn docker container for ansible and login


set -e -x


# Setup host networking
#sudo sysctl net.ipv4.conf.all.forwarding=1
#sudo iptables -P FORWARD ACCEPT


# Build container
export DOCKER_BUILDKIT=1
if [[ "$@" == "-f" ]]; then

    # Cleanup old containers and images
    if [[ "$(docker ps -a -q)" != "" ]]; then
        docker stop $(docker ps -a -q)
        docker rm $(docker ps -a -q)
    fi
    yes | docker image prune -a

    # Build from scratch
    docker build --progress=plain --file ansible-cake/docker/Dockerfile --network host --no-cache --ssh default -t "ansible-cake" .

else
    # Build with cache
    docker build --progress=plain --file ansible-cake/docker/Dockerfile --network host --ssh default -t "ansible-cake" .

fi


# Create network
docker network ls | grep cakenet 1>/dev/null || docker network create --subnet=10.53.12.0/24 cakenet

# Start container
docker run \
    --hostname ansible-cake \
    --ip 10.53.12.5 \
    --net=cakenet \
    --volume $SSH_AUTH_SOCK:/ssh-agent \
    --volume $(gpgconf --list-dirs agent-extra-socket):/home/ansible/.gnupg/S.gpg-agent \
    --volume /run/user/1000/:/run/user/1000/:ro \
    --env SSH_AUTH_SOCK=/ssh-agent \
    --mount src=~/.ssh,target=/home/ansible/.ssh,type=bind \
    --mount src=~/.gnupg,target=/home/ansible/.gnupg,type=bind \
    --mount src=~/.gnupg2,target=/home/ansible/.gnupg2,type=bind \
    --mount src=`pwd`,target=/home/ansible/playbook,type=bind -it ansible-cake
    # --mount src=`pwd`/ansible-cake,target=/usr/local/src/ansible-cake,type=bind -it ansible-cake  # TODO only for development, otherwise git clone!
