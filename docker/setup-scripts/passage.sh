#!/bin/bash
#
# Install passage (pass password-store fork using age encryption (https://github.com/FiloSottile/passage)

set -e -x


cd /usr/local/src/
git clone https://github.com/FiloSottile/passage.git
cd passage
make install
ln -sf /usr/bin/passage /usr/bin/pass
echo 'complete -o filenames -F _pass pass' >> /usr/share/bash-completion/completions/passage

#su -l ansible -c '/usr/local/go/bin/go install github.com/Mic92/ssh-to-age/cmd/ssh-to-age@latest'

# Map Docker’s TARGETARCH to Go arch
GOARCH_GUESS=${TARGETARCH:-$(uname -m)}
case "$GOARCH_GUESS" in
  aarch64) GOARCH_GUESS=arm64 ;;
  x86_64)  GOARCH_GUESS=amd64 ;;
esac

su -l ansible -c "CGO_ENABLED=0 GOOS=linux GOARCH=$GOARCH_GUESS /usr/local/go/bin/go install github.com/Mic92/ssh-to-age/cmd/ssh-to-age@latest"
