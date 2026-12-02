#!/bin/bash
# TP4 - Atelier 3 : depot de logiciels local (RHEL 9)
# Memo des commandes executees (utilisateur avec sudo). Ne pas lancer tel quel.

# Q1  Apache
sudo dnf install httpd

# Q2  Repertoire du depot
sudo mkdir -p /var/www/html/mon_depot
ls -ld /var/www/html/mon_depot

# Q3  Telechargement de wireshark + dependances sans installation
sudo yum install --downloadonly --downloaddir=/var/www/html/mon_depot wireshark

# Q4  Outil de creation de depot, copie directe des RPM, metadonnees
sudo dnf install -y createrepo_c
sudo dnf download --resolve --destdir=/var/www/html/mon_depot wireshark
sudo createrepo /var/www/html/mon_depot
ls -lh /var/www/html/mon_depot

# Q5  Declaration du depot
sudo gedit /etc/yum.repos.d/mon_depot.repo
#   [mon_depot]
#   name=Mon Depot Local
#   baseurl=file:///var/www/html/mon_depot
#   gpgcheck=0
#   enabled=1
dnf repolist

# Q6  Desactivation temporaire des depots officiels
sudo dnf config-manager --set-disabled rhel-9-for-x86_64-appstream-rpms rhel-9-for-x86_64-baseos-rpms
dnf repolist

# Q7  Installation depuis le depot local + verification
sudo dnf install wireshark
dnf list installed wireshark

# Remise en etat
sudo dnf config-manager --set-enabled rhel-9-for-x86_64-appstream-rpms rhel-9-for-x86_64-baseos-rpms
dnf repolist
