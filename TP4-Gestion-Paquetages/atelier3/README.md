# TP n°4 – Atelier 3 : Création d'un dépôt de logiciels local

![RHEL 9](https://img.shields.io/badge/OS-RHEL%209-red)
![Outils](https://img.shields.io/badge/Outils-httpd%20%7C%20dnf%20%7C%20createrepo__c-blue)
![Module](https://img.shields.io/badge/Module-Administration%20Unix-green)

| | |
|---|---|
| **École** | EMSI – École Marocaine des Sciences de l'Ingénieur |
| **Module** | Administration Unix – 4IIR |
| **Encadrante** | Mme. Berraho Sanae |
| **Réalisé par** | Jamoud El Houcine |
| **Année universitaire** | 2026/2027 |
| **Environnement** | Red Hat Enterprise Linux 9 (x86_64), poste de TP, session de l'utilisateur `badr` (droits `sudo`) |

---

## Table des matières

1. [Objectif](#1-objectif)
2. [Principe d'un dépôt local](#2-principe-dun-dépôt-local)
3. [Réalisation (Q1 à Q7)](#3-réalisation-de-latelier)
4. [Récapitulatif](#4-récapitulatif)
5. [Conclusion](#5-conclusion)

---

## 1. Objectif

Mettre en place un **dépôt de logiciels local** avec `httpd` (Apache), `dnf`/`yum` et `createrepo`, puis prouver qu'un paquetage complexe (`wireshark` et ses dépendances) peut être installé **uniquement** depuis ce dépôt, sans accès aux dépôts officiels de Red Hat.

## 2. Principe d'un dépôt local

Un dépôt est un répertoire qui contient des fichiers `.rpm` **et** un sous-répertoire `repodata/` (métadonnées : liste des paquetages, versions, dépendances). `dnf` s'en sert pour résoudre les dépendances. La démarche :

```
1. rassembler les RPM (paquetage + dépendances)  →  /var/www/html/mon_depot
2. générer les métadonnées                        →  createrepo
3. déclarer le dépôt                              →  /etc/yum.repos.d/mon_depot.repo
```

---

## 3. Réalisation de l'atelier

### Q1 – Installer Apache (`httpd`)

```bash
sudo dnf install httpd
```

![Résolution des dépendances de httpd](screenshots/q01-install-httpd-resolution.png)

![Fin de l'installation de httpd](screenshots/q01-install-httpd-fin.png)

**Résultat :** 11 paquetages sont installés depuis `rhel-9-for-x86_64-appstream-rpms` (2,2 Mo téléchargés, 6,1 Mo installés) : `httpd-2.4.62-13.el9_8.9` avec ses dépendances (`httpd-core`, `httpd-filesystem`, `httpd-tools`, `apr`, `apr-util`, `apr-util-bdb`, `redhat-logos-httpd`) et trois dépendances faibles (`apr-util-openssl`, `mod_http2`, `mod_lua`). La transaction se termine par `Complete!`.
Apache publie le contenu de `/var/www/html`, répertoire où sera placé le dépôt.

---

### Q2 – Créer le répertoire du dépôt

```bash
sudo mkdir -p /var/www/html/mon_depot
ls -ld /var/www/html/mon_depot
```

![Création du répertoire](screenshots/q02-mkdir-depot.png)

**Résultat :** le répertoire existe avec les droits `drwxr-xr-x`, propriétaire `root:root`.

---

### Q3 – Télécharger `wireshark` sans l'installer

```bash
sudo yum install --downloadonly --downloaddir=/var/www/html/mon_depot wireshark
```

![Résolution de wireshark en mode downloadonly](screenshots/q03-downloadonly-resolution.png)

![Téléchargement des 14 paquetages](screenshots/q03-downloadonly-fin.png)

**Résultat :** `yum` calcule la transaction : **14 paquetages** (`wireshark-3.4.10-14.el9_9` et 13 dépendances : `wireshark-cli`, `libsmi`, `openal-soft`, `pcre2-utf16`, `qt5-qtbase`, `qt5-qtbase-common`, `qt5-qtbase-gui`, `qt5-qtdeclarative`, `qt5-qtmultimedia`, `xcb-util-image`, `xcb-util-keysyms`, `xcb-util-renderutil`, `xcb-util-wm`), soit 42 Mo à télécharger et 179 Mo une fois installés. Le message final précise que `YUM will only download packages for the transaction`, sans les installer.

> **Observation :** le message de fin indique que les paquetages sont *conservés dans le cache* de dnf jusqu'à la prochaine transaction réussie. Pour être certain d'avoir les fichiers `.rpm` directement dans le répertoire du dépôt, ils sont téléchargés explicitement à la question suivante avec `dnf download`.

---

### Q4 – Créer le dépôt avec `createrepo`

```bash
sudo dnf install -y createrepo_c
sudo dnf download --resolve --destdir=/var/www/html/mon_depot wireshark
sudo createrepo /var/www/html/mon_depot
ls -lh /var/www/html/mon_depot
```

![Installation de createrepo_c](screenshots/q04-install-createrepo-c.png)

![Téléchargement dans le dépôt, createrepo et contenu du répertoire](screenshots/q04-dnf-download-et-createrepo.png)

**Résultat :**

- Sur RHEL 9, l'outil est fourni par le paquetage **`createrepo_c`** (2 paquetages installés : `createrepo_c` et `createrepo_c-libs`, version 0.20.1-4.el9). La commande `createrepo` reste utilisable.
- `dnf download --resolve --destdir=…` copie les **14 fichiers `.rpm`** (wireshark et ses dépendances) directement dans `/var/www/html/mon_depot`.
- `createrepo` analyse le répertoire (`Directory walk done - 14 packages`) et crée le sous-répertoire **`repodata/`**. Le `ls -lh` montre environ 43 Mo : les 14 RPM et `repodata`.

---

### Q5 – Déclarer le dépôt dans `/etc/yum.repos.d/mon_depot.repo`

```bash
sudo gedit /etc/yum.repos.d/mon_depot.repo
dnf repolist
```

Contenu du fichier :

```ini
[mon_depot]
name=Mon Depot Local
baseurl=file:///var/www/html/mon_depot
gpgcheck=0
enabled=1
```

![Fichier mon_depot.repo dans gedit](screenshots/q05-gedit-mon-depot-repo.png)

![mon_depot dans dnf repolist](screenshots/q05-repolist-mon-depot.png)

| Paramètre | Rôle |
|-----------|------|
| `[mon_depot]` | Identifiant du dépôt |
| `name` | Nom affiché dans `dnf repolist` |
| `baseurl` | Emplacement du dépôt (`file://` = répertoire local) |
| `gpgcheck=0` | Pas de vérification de signature GPG (acceptable en TP uniquement) |
| `enabled=1` | Dépôt actif |

**Résultat :** `dnf repolist` liste désormais `mon_depot` (Mon Depot Local) à côté de `rhel-9-for-x86_64-appstream-rpms` et `rhel-9-for-x86_64-baseos-rpms`.

> Les avertissements `dconf-WARNING … dbus-launch` affichés dans le terminal sont émis par `gedit` lancé en `sudo` ; ils sont sans conséquence sur l'enregistrement du fichier. Le message `Not root, Subscription Management repositories not updated` apparaît car `dnf repolist` est lancé sans `sudo`.

---

### Q6 – Désactiver temporairement les deux dépôts officiels

```bash
sudo dnf config-manager --set-disabled rhel-9-for-x86_64-appstream-rpms rhel-9-for-x86_64-baseos-rpms
dnf repolist
```

![Dépôts officiels désactivés](screenshots/q06-depots-officiels-desactives.png)

**Résultat :** `dnf repolist` ne liste plus que **`mon_depot`**. L'installation suivante ne peut donc pas utiliser les serveurs de Red Hat.

---

### Q7 – Installer `wireshark` depuis le dépôt local

```bash
sudo dnf install wireshark
dnf list installed wireshark
```

![Résolution depuis mon_depot](screenshots/q07-install-wireshark-resolution.png)

![Installation terminée](screenshots/q07-install-wireshark-fin.png)

![Vérification de l'installation](screenshots/q07-verification-wireshark.png)

**Résultat :**

- Dans le tableau de la transaction, la colonne **Repository** indique **`mon_depot`** pour `wireshark` et pour chacune de ses 13 dépendances : l'installation vient bien du dépôt local. Total : 14 paquetages, 42 Mo, 179 Mo installés.
- La transaction se termine par `Complete!` et `dnf list installed wireshark` confirme la présence de `wireshark.x86_64`.
- Le dépôt local fournit donc le paquetage **et** ses dépendances, ce qui était impossible avec `rpm -ivh` seul (Atelier 1).

**Remise en état des dépôts officiels :**

```bash
sudo dnf config-manager --set-enabled rhel-9-for-x86_64-appstream-rpms rhel-9-for-x86_64-baseos-rpms
dnf repolist
```

![Réactivation des dépôts officiels](screenshots/q07-reactivation-depots-officiels.png)

`dnf repolist` liste de nouveau `mon_depot`, AppStream et BaseOS.

---

## 4. Récapitulatif

| Q | Objectif | Commande clé | Résultat |
|---|----------|--------------|----------|
| 1 | Installer Apache | `sudo dnf install httpd` | 11 paquetages (`httpd-2.4.62`) |
| 2 | Créer le répertoire | `sudo mkdir -p /var/www/html/mon_depot` | Répertoire créé |
| 3 | Télécharger `wireshark` | `yum install --downloadonly --downloaddir=… wireshark` | 14 paquetages, 42 Mo |
| 4 | Générer les métadonnées | `sudo createrepo /var/www/html/mon_depot` | 14 paquetages indexés, `repodata/` créé |
| 5 | Déclarer le dépôt | `/etc/yum.repos.d/mon_depot.repo` | `mon_depot` visible dans `dnf repolist` |
| 6 | Désactiver les dépôts officiels | `dnf config-manager --set-disabled …` | Seul `mon_depot` reste actif |
| 7 | Installer depuis le dépôt local | `sudo dnf install wireshark` | 14 paquetages depuis `mon_depot` |

## 5. Conclusion

Cet atelier a permis de construire un dépôt local à partir de RPM téléchargés, d'y générer les métadonnées avec `createrepo`, de le déclarer dans `/etc/yum.repos.d/` et de vérifier qu'il suffit à installer `wireshark` avec toutes ses dépendances, même avec les dépôts officiels désactivés. Publié avec `httpd`, ce dépôt pourrait servir plusieurs machines (`baseurl=http://<serveur>/mon_depot`). En production, on activerait `gpgcheck=1` avec la clé de signature des paquetages.

---

⬅️ [Atelier 2](../atelier2/README.md) · [Sommaire TP4](../README.md)
