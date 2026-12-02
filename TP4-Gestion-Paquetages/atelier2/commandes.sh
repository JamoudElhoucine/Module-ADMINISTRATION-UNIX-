#!/bin/bash
# TP4 - Atelier 2 : gestion de paquetages avec dnf (RHEL 9)
# Memo des commandes (en root). Ne pas lancer ce script tel quel.

# Q1  dnf est-il installe ?
rpm -q dnf
dnf --version

# Q2  Installer wireshark (dependances resolues automatiquement)
dnf install wireshark

# Q3  Verifier l'installation
rpm -q wireshark
dnf list installed wireshark

# Q4  Mises a jour disponibles
dnf check-update

# Q5  Mise a jour du systeme (long, optionnel)
dnf upgrade

# Q6  Historique, details, annulation (remplacer <ID> par l'ID releve)
dnf history list
dnf history info <ID>
dnf history undo <ID>

# Q7  Infos sur zsh (installe ou non)
dnf info zsh

# Q8  Paquetage fournissant /usr/share/magic
dnf provides /usr/share/magic

# Q9-Q12  Groupes de paquets
dnf group list
dnf group info "System Tools"
dnf group install "System Tools"
dnf group remove "System Tools"

# Q13  Depots actifs
dnf repolist

# Q14  Fichier des depots officiels (RHEL 9)
vi /etc/yum.repos.d/redhat.repo

# Q15  Desactiver AppStream : enabled = 0 dans la section
#      [rhel-9-for-x86_64-appstream-rpms]
# Q16  Verifier
dnf repolist

# Q17  Reactiver AppStream
yum-config-manager --enable rhel-9-for-x86_64-appstream-rpms
# si "commande introuvable" :
dnf config-manager --set-enabled rhel-9-for-x86_64-appstream-rpms
dnf repolist
