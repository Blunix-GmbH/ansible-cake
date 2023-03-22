# syntax=docker/dockerfile:1.0.0-experimental

FROM debian:bullseye
LABEL maintainer="Blunix GmbH riot/element chat: @blunix:matrix.org"



# Copy and run setup scripts
# RUN --mount=type=ssh /bin/my-command

RUN  mkdir -vp /usr/local/src/ansible-cake/docker/setup-scripts
COPY docker/setup-scripts/basics.sh /usr/local/src/ansible-cake/docker/setup-scripts/basics.sh
COPY docker/setup-scripts/templates/cake-bash-completion.sh /etc/bash_completion.d/cake-prompt
RUN  /usr/local/src/ansible-cake/docker/setup-scripts/basics.sh

COPY docker/setup-scripts/apt-packages.sh /usr/local/src/ansible-cake/docker/setup-scripts/apt-packages.sh
RUN  /usr/local/src/ansible-cake/docker/setup-scripts/apt-packages.sh

COPY docker/setup-scripts/gpg-tui.sh /usr/local/src/ansible-cake/docker/setup-scripts/gpg-tui.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/gpg-tui.sh

COPY docker/setup-scripts/terraform.sh /usr/local/src/ansible-cake/docker/setup-scripts/terraform.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/terraform.sh

COPY docker/setup-scripts/pip-packages.sh /usr/local/src/ansible-cake/docker/setup-scripts/pip-packages.sh
COPY requirements.txt /usr/local/src/playbook-requirements.txt
RUN /usr/local/src/ansible-cake/docker/setup-scripts/pip-packages.sh

COPY docker/setup-scripts/dynamic-inventory-password-store.sh /usr/local/src/ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh

COPY docker/setup-scripts/browser.sh /usr/local/src/ansible-cake/docker/setup-scripts/browser.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/browser.sh

COPY docker/setup-scripts/golang.sh /usr/local/src/ansible-cake/docker/setup-scripts/golang.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/golang.sh

ARG REBUILD_FROM_HERE=rebuild-from-here-6

COPY docker/setup-scripts/ansible-roles.sh /usr/local/src/ansible-cake/docker/setup-scripts/ansible-roles.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/ansible-roles.sh

COPY docker/setup-scripts/finalize.sh /usr/local/src/ansible-cake/docker/setup-scripts/finalize.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/finalize.sh

COPY ansible-cake /usr/local/bin/cake

RUN  mkdir -vp /usr/local/src/ansible-cake/functions /usr/local/src/ansible-cake/scripts
COPY functions/* /usr/local/src/ansible-cake/functions/

COPY scripts/* /usr/local/src/ansible-cake/scripts/

RUN  chown -v root:root /usr/local/bin/cake /usr/local/src/ansible-cake
RUN  chmod -vR 755 /usr/local/bin/cake /usr/local/src/ansible-cake

# Fix for OSX ssh-agent
# Ref https://github.com/drud/ddev/blob/master/containers/ddev-ssh-agent/Dockerfile
RUN mkdir -vp /tmp/.ssh-agent && chmod -v 777 /tmp/.ssh-agent


# Define entrypoint script
ENV DISPLAY :0
COPY docker/entrypoint.sh /usr/local/src/ansible-cake/docker/entrypoint.sh
#USER ansible
USER root
ENTRYPOINT ["/usr/local/src/ansible-cake/docker/entrypoint.sh"]
