# TP n°4 – Atelier 2 : Installation et gestion de paquetages avec `dnf`

![RHEL 9](https://img.shields.io/badge/OS-RHEL%209-red)
![Outil](https://img.shields.io/badge/Outil-dnf-blue)
![Module](https://img.shields.io/badge/Module-Administration%20Unix-green)

| | |
|---|---|
| **École** | EMSI – École Marocaine des Sciences de l'Ingénieur |
| **Module** | Administration Unix – 4IIR |
| **Encadrante** | Mme. Berraho Sanae |
| **Réalisé par** | *[Nom Prénom]* |
| **Année universitaire** | 2026/2027 |
| **Date de réalisation** | *[JJ/MM/AAAA]* |
| **Environnement** | Red Hat Enterprise Linux 9 (salle de TP) |

> Les passages `[À compléter : …]` correspondent à des valeurs propres à la machine (nombres de paquetages, versions…) à renseigner d'après les captures.

---

## Table des matières

1. [Objectif](#1-objectif)
2. [`rpm` et `dnf` : rappel](#2-rpm-et-dnf--rappel)
3. [Réalisation (Q1 à Q17)](#3-réalisation-de-latelier)
4. [Récapitulatif](#4-récapitulatif-des-commandes)
5. [Conclusion](#5-conclusion)

---

## 1. Objectif

Utiliser `dnf`, le gestionnaire de paquetages de haut niveau de RHEL 9, pour installer des logiciels **avec résolution automatique des dépendances**, mettre à jour le système, gérer l'historique des transactions, manipuler les groupes de paquets et administrer les dépôts.

Toutes les commandes sont exécutées en **root**.

## 2. `rpm` et `dnf` : rappel

| | `rpm` | `dnf` |
|---|---|---|
| Niveau | Bas niveau (fichiers `.rpm`) | Haut niveau (dépôts) |
| Dépendances | Signalées, **non résolues** | Résolues et installées automatiquement |
| Source | Fichier local | Dépôts configurés (`/etc/yum.repos.d/`) |
| Historique / annulation | Non | Oui (`dnf history`) |
| Groupes de paquets | Non | Oui (`dnf group`) |

---

## 3. Réalisation de l'atelier

### Q1 – `dnf` est-il installé ?

```bash
rpm -q dnf
dnf --version
```

![dnf installé](screenshots/q01-dnf-verification.png)

`rpm -q` interroge la base RPM locale ; `dnf --version` donne la version de `dnf` et de `rpm`. Sur RHEL 9, `yum` est un simple alias de `dnf`.
**Résultat :** `[À compléter : dnf-x.y.z installé]`.

---

### Q2 – Installer `wireshark` avec `dnf`

```bash
dnf install wireshark
```

![Résolution des dépendances](screenshots/q02-wireshark-resolution.png)

![Fin de l'installation](screenshots/q02-wireshark-fin.png)

Contrairement à `rpm -ivh` (Atelier 1, échec sur les dépendances), `dnf` lit les métadonnées des dépôts, calcule l'arbre de dépendances (bibliothèques Qt5, `wireshark-cli`, `libsmi`, …) et télécharge tout dans la même transaction. À la première installation, il peut aussi importer la clé GPG de Red Hat.
**Résultat :** `[À compléter : N paquetages installés, X Mo téléchargés]`, transaction terminée par `Complete!` (`Terminé !`).

---

### Q3 – Vérifier l'installation

```bash
rpm -q wireshark
dnf list installed wireshark
```

![Vérification de wireshark](screenshots/q03-wireshark-verification.png)

`dnf list installed` indique aussi le dépôt d'origine (colonne `@…`).
**Résultat :** `[À compléter : wireshark-x.y.z installé depuis @dépôt]`.

---

### Q4 – Mises à jour disponibles

```bash
dnf check-update
```

![Mises à jour disponibles](screenshots/q04-check-update.png)

Synchronise les métadonnées des dépôts et liste les paquetages pour lesquels une version plus récente existe, **sans rien modifier**.

---

### Q5 – Mise à jour du système

```bash
dnf upgrade
```

![Résumé de la transaction](screenshots/q05-upgrade-resume.png)

![Fin de la mise à jour](screenshots/q05-upgrade-fin.png)

Installe les versions les plus récentes de tous les paquetages. **Résultat :** `[À compléter : N paquetages installés / N mis à jour, volume total]`. Un nouveau noyau installé n'est actif qu'après redémarrage.

> *Opération longue : réalisée uniquement si la bande passante le permet, comme l'indique l'énoncé.*

---

### Q6 – Historique, détail d'une transaction et annulation

```bash
dnf history list
dnf history info <ID>
dnf history undo <ID>
```

*(`<ID>` = identifiant de la transaction « install wireshark » relevé dans la liste.)*

![Historique](screenshots/q06-history-list.png)

![Détail de la transaction](screenshots/q06-history-info.png)

![Annulation](screenshots/q06-history-undo.png)

`history list` liste les transactions ; `history info` détaille celle de `wireshark` (date, utilisateur, paquetages, dépôt) ; `history undo` l'inverse : `wireshark` **et** les dépendances installées avec lui sont désinstallés.
**Résultat :** `[À compléter : ID = …, N paquetages supprimés]`.

---

### Q7 – Informations sur `zsh` (installé ou non)

```bash
dnf info zsh
```

![dnf info zsh](screenshots/q07-info-zsh.png)

Contrairement à `rpm -qi` (paquetages installés uniquement), `dnf info` consulte aussi les dépôts. Le paquetage apparaît sous **Available Packages** s'il n'est pas installé.
**Résultat :** `[À compléter : version, taille, dépôt, licence]`.

---

### Q8 – Paquetage fournissant `/usr/share/magic`

```bash
dnf provides /usr/share/magic
```

![dnf provides](screenshots/q08-provides-magic.png)

`dnf provides` cherche, dans les listes de fichiers des dépôts, quel paquetage contient un chemin donné.
**Résultat :** `[À compléter : nom du paquetage, dépôt]`.

---

### Q9 – Liste des groupes de paquets

```bash
dnf group list
```

![Groupes de paquets](screenshots/q09-group-list.png)

Un groupe rassemble des paquetages liés à une même fonction pour les installer ou les supprimer en une fois. La commande distingue les *environnements* (Server, Workstation, …) et les *groupes* (dont **System Tools**), installés ou disponibles.

---

### Q10 – Informations sur le groupe « System Tools »

```bash
dnf group info "System Tools"
```

![Détail du groupe](screenshots/q10-group-info.png)

Affiche la description du groupe et ses paquetages **obligatoires**, **par défaut** et **optionnels**.

---

### Q11 – Installer le groupe « System Tools »

```bash
dnf group install "System Tools"
```

![Installation du groupe](screenshots/q11-group-install.png)

Installe en une transaction les paquetages du groupe (par défaut et obligatoires) et leurs dépendances.
**Résultat :** `[À compléter : N paquetages installés]`.

---

### Q12 – Désinstaller le groupe « System Tools »

```bash
dnf group remove "System Tools"
```

![Suppression du groupe](screenshots/q12-group-remove.png)

Supprime les paquetages du groupe et les dépendances devenues inutiles.
**Résultat :** `[À compléter : N paquetages supprimés, espace libéré]`.

---

### Q13 – Dépôts actifs

```bash
dnf repolist
```

![Dépôts actifs](screenshots/q13-repolist-initial.png)

Liste les dépôts avec `enabled=1` définis dans `/etc/yum.repos.d/`.
**Résultat :** `[À compléter : BaseOS et AppStream actifs]`.

---

### Q14 – Fichier de configuration des dépôts officiels

> L'énoncé parle de RHEL 8 ; sur **RHEL 9**, les dépôts officiels sont décrits dans `/etc/yum.repos.d/redhat.repo` (géré par *subscription-manager*).

```bash
vi /etc/yum.repos.d/redhat.repo
```

![Fichier redhat.repo](screenshots/q14-redhat-repo.png)

Chaque section `[identifiant]` définit un dépôt : `name`, `baseurl`, `enabled` (1 = actif, 0 = désactivé), `gpgcheck`, `gpgkey`.

---

### Q15 et Q16 – Désactiver AppStream et vérifier

Dans `redhat.repo`, section `[rhel-9-for-x86_64-appstream-rpms]`, passer `enabled = 1` à `enabled = 0`, enregistrer, puis :

```bash
dnf repolist
```

![AppStream désactivé](screenshots/q15-q16-appstream-disabled.png)

**Résultat :** `[À compléter : seul BaseOS reste dans la liste]`.

---

### Q17 – Réactiver AppStream avec `yum-config-manager`

```bash
yum-config-manager --enable rhel-9-for-x86_64-appstream-rpms
dnf repolist
```

![Réactivation d'AppStream](screenshots/q17-reactivation.png)

Si `yum-config-manager` est introuvable (paquetage `yum-utils` absent), le plugin `dnf` équivalent est :
`dnf config-manager --set-enabled rhel-9-for-x86_64-appstream-rpms`.
**Résultat :** `[À compléter : BaseOS et AppStream de nouveau actifs]`.

---

## 4. Récapitulatif des commandes

| Q | Objectif | Commande |
|---|----------|----------|
| 1 | Vérifier `dnf` | `rpm -q dnf`, `dnf --version` |
| 2 | Installer `wireshark` | `dnf install wireshark` |
| 3 | Vérifier | `rpm -q wireshark`, `dnf list installed wireshark` |
| 4 | Mises à jour disponibles | `dnf check-update` |
| 5 | Mettre à jour | `dnf upgrade` |
| 6 | Historique / annulation | `dnf history list`, `info <ID>`, `undo <ID>` |
| 7 | Infos paquetage | `dnf info zsh` |
| 8 | Qui fournit un fichier | `dnf provides /usr/share/magic` |
| 9–12 | Groupes | `dnf group list / info / install / remove` |
| 13 | Dépôts actifs | `dnf repolist` |
| 14–16 | Éditer / désactiver un dépôt | `vi /etc/yum.repos.d/redhat.repo`, `dnf repolist` |
| 17 | Réactiver un dépôt | `yum-config-manager --enable …` / `dnf config-manager --set-enabled …` |

## 5. Conclusion

Cet atelier montre l'apport de `dnf` par rapport à `rpm` : résolution automatique des dépendances (ce qui a permis d'installer `wireshark`), historique et annulation des transactions, installation par groupes, et gestion centralisée des dépôts. L'Atelier 3 s'appuie sur ces notions pour créer un dépôt local.

---

⬅️ [Atelier 1](../atelier1/README.md) · [Sommaire TP4](../README.md) · ➡️ [Atelier 3](../atelier3/README.md)
