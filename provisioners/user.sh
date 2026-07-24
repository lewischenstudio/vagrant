#!/usr/bin/env bash
#
# Provisions an Ubuntu 20.04 Vagrant box for cloud development. This script
# handles all the provisioning as the user. See the *_root.sh script for
# provisioning as root.
#
set -e

# *****************************************
# Config
# *****************************************
readonly nvm_version="v0.39.3"
readonly node_version="16.15.0"

# *****************************************
# Configure Bash.
# *****************************************
echo "********** Add Bash customizations."

# Quote the terminator symbol to not evaluate anything in the multiline string.
cat <<"EOBASHRC" >> "$HOME/.bashrc"

# ********** BASH CUSTOMIZATIONS **********

# Configure terminal prompt.
parse_git_branch() {
    git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/(\1)/'
}
export PS1='\[\e[0;32m\]\u@\h\[\e[m\] \[\e[1;36m\]\w\[\e[1;33m\] $(parse_git_branch)\[\e[m\] \[\e[1;32m\]\n$\[\e[m\] \[\e[1;37m\]'
export CLICOLOR=1
export LSCOLORS=gxfxcxdxbxegedabagacad

EOBASHRC


# *****************************************
# Install NVM and Node.
# *****************************************

# https://github.com/nvm-sh/nvm#installation-and-update

echo "********** Install nvm to manage multiple Node.js installs."
curl https://raw.githubusercontent.com/creationix/nvm/master/install.sh | bash

source $HOME/.bashrc # This loads nvm


echo "********** Install Node $node_version."
nvm install "$node_version"
nvm use "$node_version"

reboot

# FIN
