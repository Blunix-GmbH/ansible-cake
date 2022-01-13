# syntax=docker/dockerfile:1.0.0-experimental

FROM debian:bullseye
LABEL maintainer="Blunix GmbH riot/element chat: @blunix:matrix.org"



# Copy ansible-cake/docker directory from the playbook root
RUN mkdir -p /usr/local/src/ansible-cake/docker/setup-scripts


# Copy and run setup scripts
#RUN --mount=type=ssh /bin/my-command
COPY ansible-cake/docker/setup-scripts/basics.sh /usr/local/src/ansible-cake/docker/setup-scripts/basics.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/basics.sh

COPY ansible-cake/docker/setup-scripts/apt-packages.sh /usr/local/src/ansible-cake/docker/setup-scripts/apt-packages.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/apt-packages.sh

COPY ansible-cake/docker/setup-scripts/gpg-tui.sh /usr/local/src/ansible-cake/docker/setup-scripts/gpg-tui.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/gpg-tui.sh

COPY ansible-cake/docker/setup-scripts/terraform.sh /usr/local/src/ansible-cake/docker/setup-scripts/terraform.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/terraform.sh

COPY ansible-cake/docker/setup-scripts/pip-packages.sh /usr/local/src/ansible-cake/docker/setup-scripts/pip-packages.sh
COPY requirements.txt /usr/local/src/playbook-requirements.txt
RUN /usr/local/src/ansible-cake/docker/setup-scripts/pip-packages.sh

COPY ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh /usr/local/src/ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh

COPY ansible-cake/docker/setup-scripts/ansible-roles.sh /usr/local/src/ansible-cake/docker/setup-scripts/ansible-roles.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/ansible-roles.sh

COPY ansible-cake/docker/setup-scripts/browser.sh /usr/local/src/ansible-cake/docker/setup-scripts/browser.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/browser.sh

COPY ansible-cake/docker/setup-scripts/finalize.sh /usr/local/src/ansible-cake/docker/setup-scripts/finalize.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/finalize.sh

# Fix for OSX ssh-agent
# Ref https://github.com/drud/ddev/blob/master/containers/ddev-ssh-agent/Dockerfile
RUN mkdir /tmp/.ssh-agent && chmod 777 /tmp/.ssh-agent


# Define entrypoint script
ENV DISPLAY :0
COPY ansible-cake/docker/entrypoint.sh /usr/local/src/ansible-cake/docker/entrypoint.sh
USER ansible
ENTRYPOINT ["/usr/local/src/ansible-cake/docker/entrypoint.sh"]
