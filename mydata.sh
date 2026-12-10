#!/bin/bash
set -e

apt-get update -y
apt-get install -y nginx docker.io

systemctl enable nginx
systemctl start nginx

systemctl enable docker
systemctl start docker

echo "Terraform EC2 Server 1" > /var/www/html/index.html