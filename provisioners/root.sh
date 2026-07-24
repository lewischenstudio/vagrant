#!/usr/bin/env bash
#
# Provisions an Ubuntu 20.04 Vagrant box for Local Project development. 
# This script handles all the provisioning as root. See the *_user.sh script 
# for provisioning as the user.
#
set -e

# *****************************************
# Config
# *****************************************

# See the *_user.sh script for languages installed by version managers like
# pyenv. And if a version is not specified here or the *_user.sh script, assume
# one of the scripts installs the latest version available on Ubuntu 20.04,
# preferring LTS's if they exist.
readonly postgresql_major_version="12"
readonly terraform_version="1.3.7"

# *****************************************
# Update Ubuntu.
# *****************************************
echo "********** Update Ubuntu."

# Set apt-get to non-interactive. Still need to pass in -y.
export DEBIAN_FRONTEND=noninteractive
apt-get update

# *****************************************
# Install build/install dependencies.
# *****************************************

# There may be some repetition in the install lists. That's ok.

echo "********** Install Docker install dependencies."
# https://docs.docker.com/install/linux/docker-ce/ubuntu/
apt install docker.io
snap install docker
sudo usermod -aG docker $USER


echo "********** Install the Python build dependencies."
# https://github.com/pyenv/pyenv/wiki/common-build-problems
apt-get install -y make build-essential libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm libncurses5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev


echo "********** Install the Python psycopg2-binary (PostgreSQL ORM) build dependencies."
# https://www.psycopg.org/docs/install.html
apt-get install -y libpq-dev python3-dev python3.8-venv


echo "********** Install other build/install dependencies."
apt-get install -y unzip xz-utils


# *****************************************
# Install cloud tools.
# *****************************************

echo "********** Install the latest stable AWS CLI."
# https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2-linux.html
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
rm -f awscliv2.zip
/usr/local/bin/aws --version


echo "********** Configure Docker to run without sudo."
# https://docs.docker.com/install/linux/linux-postinstall/
# docker group already exists
usermod -aG docker vagrant


echo "********** Install Terraform ${terraform_version}."
# https://www.terraform.io/downloads.html
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common
wget https://releases.hashicorp.com/terraform/${terraform_version}/terraform_${terraform_version}_linux_amd64.zip
unzip terraform_${terraform_version}_linux_amd64.zip
mv terraform /usr/local/bin/
rm -f terraform_${terraform_version}_linux_amd64.zip


# *****************************************
# Install Local Project dependencies.
# *****************************************

echo "********** Install PostgreSQL ${postgresql_major_version}."
# https://www.postgresql.org/download/linux/ubuntu/
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -
apt-get update -y
apt-get install -y postgresql-${postgresql_major_version}
systemctl start postgresql@${postgresql_major_version}-main
systemctl status postgresql@${postgresql_major_version}-main


echo "********** Install Redis."
# https://www.digitalocean.com/community/tutorials/how-to-install-and-secure-redis-on-ubuntu-18-04
apt-get install -y redis-server
sed -i 's/supervised no/supervised systemd/g' /etc/redis/redis.conf
systemctl restart redis.service
systemctl status redis.service

# FIN (but more in the user script)
