#!/bin/bash

dnf update -y
dnf install -y httpd

systemctl start httpd
systemctl enable httpd

echo "<h1>Welcome to Royston's AWS Cloud Project 1!</h1>" > /var/www/html/index.html