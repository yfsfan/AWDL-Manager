# AWDL Manager pour macOS

## Aperçu v0.2.0

Détection automatique des interfaces, barre de menus native, huit langues et PKG universel pour macOS 13+. Le service démarre au démarrage, le menu à la connexion (réglable séparément). Le changement de mode exige une autorisation administrateur. Aperçu non signé et non notarié ; désinstaller l'ancienne version. `make pkg` crée les fichiers dans `build/dist/`. Voir [la documentation actuelle](../README.md). La suite est une référence CLI de l'ancienne version.

**v0.1.0 — aperçu expérimental du code source.** Gère AWDL selon la route LAN réellement utilisée pour réduire la latence et la gigue Wi-Fi.

[English](../README.md) · [Sécurité](../SECURITY.md) · [Tests](TESTING.md)

## Fonctions
auto : désactive AWDL sur Wi-Fi, l'autorise sur les interfaces filaires configurées, ne modifie rien si la route est inconnue. block : désactive AWDL après sa réactivation. allow : autorise AWDL. status : affiche l'état. Écoute des événements de routage et vérification de secours toutes les cinq secondes. Ne peut pas empêcher macOS de tenter de réactiver AWDL. AirDrop et d'autres fonctions Continuity peuvent être affectés.

## Installation
macOS, Xcode Command Line Tools et droits administrateur requis. Examiner les sources et compiler sans sudo :
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
Exemple : remplacer l'IPv4 LAN et les interfaces par les valeurs réelles. Utiliser - sans interface filaire.
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
Sans SUID, modification de SIP ni téléchargement de code supplémentaire. Ne pas assouplir les permissions système en cas d'échec.

## Commandes et désinstallation
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
Désinstaller puis recompiler pour mettre à jour. Pas d'interface de barre de menus. Tests sur Mac réel, veille, énergie et basculement filaire encore nécessaires. Une route inconnue peut laisser AWDL désactivé ; utiliser allow si nécessaire. Licence MIT.
