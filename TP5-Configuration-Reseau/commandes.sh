#!/bin/bash
# TP5 - Configuration reseau sous RHEL 9 : memo des commandes (ne pas lancer tel quel)
# Remplacer ens192 par le nom reel de l'interface (voir : ip a)

### ATELIER 1 : commande ip (changements temporaires)
ip addr show
sudo ip link set ens192 down
ip a
sudo ip link set ens192 up
sudo ip addr add 192.168.1.200/24 dev ens192
ip addr show ens192
ip route show
sudo ip route add default via <PASSERELLE>
sudo ip route replace default via <PASSERELLE>
sudo ip route del default
ip route show

### ATELIER 2 : NetworkManager
sudo nmtui
nmcli connection add type ethernet con-name "ens192-static" ifname ens192 \
  ipv4.addresses 192.168.1.100/24 ipv4.gateway 192.168.1.1 \
  ipv4.dns "8.8.8.8,1.1.1.1" ipv4.method manual
nmcli connection add type ethernet con-name "ens192-dhcp" ifname ens192 ipv4.method auto
nmcli connection show
sudo nmcli connection up "ens192-static"
sudo nmcli connection up "ens192-dhcp"        # retour au DHCP
sudo nmcli connection down "ens192-dhcp"
sudo nmcli connection up "ens192-dhcp"
nmcli device status
sudo nmcli device disconnect ens192
ping -c 2 8.8.8.8                              # echec attendu
sudo nmcli device connect ens192
ping -c 2 8.8.8.8                              # succes attendu
nmcli connection modify ens192 ipv4.method manual \
  ipv4.addresses 192.168.1.100/24 ipv4.gateway 192.168.1.1 ipv4.dns "8.8.8.8,1.1.1.1"
sudo nmcli connection down ens192 && sudo nmcli connection up ens192
nmcli connection modify ens192 ipv4.method auto
sudo nmcli networking off
sudo nmcli networking on

### ATELIER 3 : fichiers, nom d'hote, /etc/hosts
sudo nmcli connection modify ens192 ipv4.gateway ""
sudo nmcli connection modify ens192 -ipv4.addresses 192.168.1.100/24
sudo nmcli networking off && sudo nmcli networking on
ip a
cat /etc/resolv.conf
sudo ls -l /etc/NetworkManager/system-connections/
sudo cat /etc/NetworkManager/system-connections/*.nmconnection
sudo hostname rhel9-temp
hostname
sudo systemctl restart systemd-hostnamed
sudo hostnamectl set-hostname rhel9-<votre-nom>
hostnamectl status
echo "192.168.1.200 serveur-test.local" | sudo tee -a /etc/hosts
ping -c 3 serveur-test.local
cat /etc/hosts
