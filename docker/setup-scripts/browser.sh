#!/bin/bash
#
# Setup firefox browser

set -e -x



# TODO use librewolf

# Install LibreWolf AppImage (browserpass plugin does not work: "Error: Attempt to postMessage on disconnected port")
#apt-get -y install libgtk-3-dev fuse3 libfuse2
#wget https://gitlab.com/librewolf-community/browser/appimage/-/package_files/17803237/download --output-document=/usr/local/src/LibreWolf.x86_64.AppImage
#chmod 755 /usr/local/src/LibreWolf.x86_64.AppImage

# Download browserpass plugin
#mkdir /home/ansible/Downloads
#wget https://addons.mozilla.org/firefox/downloads/file/3711209/browserpass-latest-fx.xpi -O /home/ansible/Downloads/browserpass.xpi
#chown -R ansible:ansible /home/ansible/Downloads

# Create "firefox" executable
#echo "/usr/local/src/LibreWolf.x86_64.AppImage \
#    file:///home/ansible/Downloads/browserpass.xpi \
#    https://backup.blu.pm \
#    https://monitoring.blu.pm \
#    https://log.blu.pm \
#    https://deploy.blu.pm \
#    https://git.blu.pm \
#    https://man.blunix.com" > /usr/local/bin/firefox




# Install firefox and browserpass plugin
apt-get -y install firefox-esr webext-browserpass

# Download plugins
mkdir -p /usr/local/src/firefox/
wget https://www.eff.org/files/https-everywhere-latest.xpi --output-document=/usr/local/src/firefox/https-everywhere.xpi
wget https://addons.mozilla.org/firefox/downloads/file/3816867/ublock_origin-1.37.2-an+fx.xpi --output-document=/usr/local/src/firefox/ublock-origin.xpi
chown -R ansible:ansible /usr/local/src/firefox

# Create "firefox" executable
cat << EOF > /usr/local/bin/firefox
#rm -rf /tmp/.mozilla /home/ansible/.mozilla
/usr/bin/firefox \
    file:///usr/local/src/firefox/https-everywhere.xpi \
    file:///usr/local/src/firefox/ublock-origin.xpi \
    https://backup.blu.pm \
    https://monitoring.blu.pm \
    https://log.blu.pm \
    https://deploy.blu.pm \
    https://git.blu.pm \
    https://git.blunix.com \
    https://man.blunix.com \
    2>&1 >/dev/null \
    &
EOF

# Symlink executable
chmod 755 /usr/local/bin/firefox
ln -sf /usr/local/bin/firefox /etc/alternatives/x-www-browser
ln -sf /usr/local/bin/firefox /usr/bin/browser
ln -sf /usr/local/bin/firefox /usr/bin/internet
