# syntax=docker/dockerfile:1.0.0-experimental

FROM debian:bullseye
LABEL maintainer="Blunix GmbH riot/element chat: @blunix:matrix.org"


# Copy ansible-cake/docker directory from the playbook root
RUN mkdir -p /usr/local/src/ansible-cake/docker
COPY ansible-cake/docker /usr/local/src/ansible-cake/docker

# Copy playbook pip requirements.txt from the playbook root
COPY requirements.txt /usr/local/src/playbook-requirements.txt


# Run setup scripts
RUN /usr/local/src/ansible-cake/docker/setup-scripts/basics.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/apt-packages.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/gpg-tui.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/terraform.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/pip-packages.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/dynamic-inventory-password-store.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/ansible-roles.sh
RUN /usr/local/src/ansible-cake/docker/setup-scripts/finalize.sh
#RUN --mount=type=ssh /bin/my-command


# Define entrypoint script
ENTRYPOINT ["/usr/local/src/ansible-cake/docker/entrypoint.sh"]
