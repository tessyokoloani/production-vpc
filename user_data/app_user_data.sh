#!/usr/bin/env bash
# Simple example: update and install nginx
yum update -y
yum install -y nginx
systemctl enable nginx
systemctl start nginx

