# TP n°5 – Configuration réseau sous RHEL 9

![RHEL 9](https://img.shields.io/badge/OS-RHEL%209-red)
![Outils](https://img.shields.io/badge/Outils-ip%20%7C%20nmcli%20%7C%20nmtui-blue)
![Module](https://img.shields.io/badge/Module-Administration%20Unix-green)

| | |
|---|---|
| **École** | EMSI – École Marocaine des Sciences de l'Ingénieur |
| **Module** | Administration Unix – 4IIR |
| **Encadrante** | Mme. Berraho Sanae |
| **Réalisé par** | Jamoud El Houcine |
| **Année universitaire** | 2026/2027 |
| **Date de réalisation** | *[JJ/MM/AAAA]* |
| **Environnement** | RHEL 9 (machine virtuelle), interface `[À compléter : ens192]`, réseau `[À compléter : x.x.x.x/24]`, passerelle `[À compléter]` |

> Les passages `[À compléter : …]` sont à renseigner d'après vos propres captures.

---

## Table des matières

1. [Objectif](#1-objectif)
2. [Atelier 1 – Commande `ip`](#2-atelier-1--configuration-réseau-avec-la-commande-ip)
3. [Atelier 2 – NetworkManager (`nmcli`, `nmtui`)](#3-atelier-2--gestion-des-connexions-avec-networkmanager)
4. [Atelier 3 – Fichiers, nom d'hôte, `/etc/hosts`](#4-atelier-3--fichiers-de-configuration-nom-dhôte-et-etchosts)
5. [Remarques](#5-remarques)
6. [Conclusion](#6-conclusion)

---

## 1. Objectif

Configurer le réseau en ligne de commande sous RHEL 9 : consulter et modifier l'état des interfaces avec `ip`, créer des profils persistants avec NetworkManager, puis gérer les fichiers de configuration, le nom d'hôte et la résolution de noms locale.

| | Commandes `ip` | `nmcli` / `nmtui` |
|---|---|---|
| Effet | **Temporaire** (perdu au redémarrage ou rechargement) | **Persistant** (profils dans `/etc/NetworkManager/system-connections/`) |

---

## 2. Atelier 1 – Configuration réseau avec la commande `ip`

### 2.1 Afficher les interfaces et adresses

```bash
ip addr show
```

![Adresses](captures/a1-01-ip-addr.png)

`ip addr show` (ou `ip a`) liste les interfaces, leur état et leurs adresses. **Résultat :** `[À compléter : interface, adresse IP/masque]`.

### 2.2 Désactiver puis réactiver l'interface

```bash
sudo ip link set ens192 down
ip a
sudo ip link set ens192 up
```

![Interface désactivée](captures/a1-02-interface-down.png)

![Interface réactivée](captures/a1-03-interface-up.png)

L'état passe à `DOWN` puis revient à `UP`. **Résultat :** `[À compléter : l'adresse a-t-elle été conservée ?]`.

### 2.3 Ajouter une seconde adresse IP

```bash
sudo ip addr add 192.168.1.200/24 dev ens192
ip addr show ens192
```

![Ajout d'une adresse](captures/a1-04-ajout-ip.png)

L'interface porte maintenant deux adresses. Elle disparaîtra au prochain redémarrage ou rechargement.

### 2.4 Gérer la route par défaut

```bash
ip route show
sudo ip route add default via <passerelle>
sudo ip route replace default via <passerelle>
sudo ip route del default
ip route show
```

![Gestion des routes](captures/a1-05-route-default.png)

![Table de routage](captures/a1-06-table-routage.png)

`add` ajoute la route, `replace` la remplace (ou la crée), `del` la supprime. **Résultat :** `[À compléter : route par défaut avant / après]`.

---

## 3. Atelier 2 – Gestion des connexions avec NetworkManager

### 3.1 Interface texte `nmtui`

```bash
sudo nmtui
```

![nmtui](captures/a2-01-nmtui.png)

### 3.2 Créer un profil statique et un profil DHCP

```bash
nmcli connection add type ethernet con-name "ens192-static" ifname ens192 \
  ipv4.addresses 192.168.1.100/24 ipv4.gateway 192.168.1.1 \
  ipv4.dns "8.8.8.8,1.1.1.1" ipv4.method manual
nmcli connection add type ethernet con-name "ens192-dhcp" ifname ens192 ipv4.method auto
nmcli connection show
```

![Création des profils](captures/a2-02-creation-profils.png)

| Paramètre | Rôle |
|-----------|------|
| `con-name` | Nom du profil |
| `ifname` | Interface concernée |
| `ipv4.method manual / auto` | IP statique / DHCP |
| `ipv4.addresses`, `ipv4.gateway`, `ipv4.dns` | Paramètres de l'IP statique |

### 3.3 Activer et basculer entre les profils

```bash
sudo nmcli connection up "ens192-static"
sudo nmcli connection up "ens192-dhcp"
sudo nmcli connection down "ens192-dhcp"
sudo nmcli connection up "ens192-dhcp"
```

![Activation du profil statique](captures/a2-03-activation-statique.png)

![Retour au DHCP](captures/a2-04-retour-dhcp.png)

![Désactivation et réactivation](captures/a2-05-profil-down-up.png)

L'activation d'un profil remplace celui en cours sur l'interface. **Résultat :** `[À compléter : adresse obtenue avec chaque profil]`.

### 3.4 État des interfaces et test de connectivité

```bash
nmcli device status
sudo nmcli device disconnect ens192
ping -c 2 8.8.8.8
sudo nmcli device connect ens192
ping -c 2 8.8.8.8
```

![État des interfaces](captures/a2-06-device-status.png)

![Interface déconnectée : ping impossible](captures/a2-07-disconnect-ping-echec.png)

![Interface reconnectée : ping réussi](captures/a2-08-connect-ping-ok.png)

**Résultat :** `[À compléter : ping en échec sans interface, réussi après reconnexion]`.

### 3.5 Modifier un profil existant

```bash
nmcli connection show
nmcli connection modify ens192 ipv4.method manual \
  ipv4.addresses 192.168.1.100/24 ipv4.gateway 192.168.1.1 ipv4.dns "8.8.8.8,1.1.1.1"
sudo nmcli connection down ens192 && sudo nmcli connection up ens192
```

![Profils existants](captures/a2-09-profils.png)

![Modification en IP statique](captures/a2-10-modification-statique.png)

![Redémarrage de la connexion](captures/a2-11-redemarrage-connexion.png)

`modify` change le profil enregistré ; il faut relancer la connexion (`down` puis `up`) pour appliquer la modification.

### 3.6 Retour en DHCP et relance du réseau

```bash
nmcli connection modify ens192 ipv4.method auto
sudo nmcli networking off
sudo nmcli networking on
```

![Retour en DHCP](captures/a2-12-retour-dhcp-reseau.png)

`nmcli networking off/on` coupe puis relance toute la connectivité gérée par NetworkManager.

---

## 4. Atelier 3 – Fichiers de configuration, nom d'hôte et `/etc/hosts`

### 4.1 Retour à une configuration propre

```bash
sudo nmcli connection modify ens192 ipv4.gateway ""
sudo nmcli connection modify ens192 -ipv4.addresses 192.168.1.100/24
sudo nmcli networking off && sudo nmcli networking on
ip a
```

![Retour au DHCP](captures/a3-01-retour-dhcp.png)

Le préfixe `-` devant `ipv4.addresses` retire une valeur d'une propriété. **Résultat :** `[À compléter : adresse DHCP retrouvée]`.

### 4.2 Fichiers de configuration

```bash
cat /etc/resolv.conf
sudo ls -l /etc/NetworkManager/system-connections/
sudo cat /etc/NetworkManager/system-connections/*.nmconnection
```

![resolv.conf](captures/a3-02-resolv-conf.png)

![Profils NetworkManager](captures/a3-03-system-connections.png)

`/etc/resolv.conf` est généré par NetworkManager (serveurs DNS). Chaque profil est stocké dans un fichier `.nmconnection`.

### 4.3 Nom d'hôte

```bash
sudo hostname rhel9-temp
hostname
sudo systemctl restart systemd-hostnamed
sudo hostnamectl set-hostname rhel9-<votre-nom>
hostnamectl status
```

![Nom d'hôte temporaire](captures/a3-04-hostname-temporaire.png)

![hostnamectl](captures/a3-05-hostnamectl.png)

`hostname` ne change le nom que jusqu'au redémarrage ; `hostnamectl set-hostname` le rend **permanent** (fichier `/etc/hostname`).

### 4.4 Résolution locale avec `/etc/hosts`

```bash
echo "192.168.1.200 serveur-test.local" | sudo tee -a /etc/hosts
ping -c 3 serveur-test.local
cat /etc/hosts
```

![Ping sur serveur-test.local](captures/a3-06-hosts-ping.png)

![Contenu de /etc/hosts](captures/a3-07-contenu-hosts.png)

**Résultat :** le nom est résolu en `192.168.1.200` (visible dans la première ligne du ping). `[À compléter : le ping aboutit-il ? si 100 % de perte, aucune machine ne répond à cette adresse sur le réseau du TP : la résolution de nom fonctionne, c'est la joignabilité qui manque.]`

---

## 5. Remarques

- **Temporaire ou persistant** : `ip` modifie le système en cours d'exécution ; `nmcli` et `nmtui` écrivent des profils persistants.
- **Profil statique sur un autre sous-réseau** : l'activer peut couper l'accès au réseau réel ; on revient alors au profil DHCP.
- **`/etc/hosts`** a priorité sur le DNS pour la résolution des noms, sans vérifier que la machine existe.

## 6. Conclusion

Ce TP a permis de distinguer les changements temporaires (`ip`) des configurations persistantes (`nmcli`, `nmtui`), de basculer entre IP statique et DHCP, de lire les fichiers de configuration réseau et de gérer le nom d'hôte et la résolution locale.

---

## Structure du dépôt

```
TP5-Configuration-Reseau/
├── README.md
├── commandes.sh
└── captures/        (a1-01 … a1-06, a2-01 … a2-12, a3-01 … a3-07)
```
