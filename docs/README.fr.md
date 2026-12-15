# AWDL Manager pour macOS

**v0.3.3 — aperçu de développement.** Gère AWDL selon la route réseau réelle pour réduire les variations de latence Wi-Fi.

[English](../README.md) · [Téléchargement](https://github.com/yfsfan/AWDL-Manager/releases) · [Sécurité](../SECURITY.md) · [Tests](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 en fonctionnement : Ethernet, AWDL activé, service actif" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 en fonctionnement : Ethernet, AWDL activé, service actif</sub></p>

v0.3.2 a fait l’objet d’un premier essai d’installation et de masquage de l’icône sur un Mac Apple Silicon. Voir le [journal de tests](TESTING.md) pour les vérifications restantes.

## Fonctions
- Automatic : inhibe AWDL sur Wi-Fi, l'autorise sur Ethernet et tente de le rétablir une fois au changement ; route inconnue inchangée. Block désactive les réactivations ; Allow autorise sans forcer en permanence.
- Si le VPN possède la route par défaut, vérifie une passerelle IPv4 physique unique ; aucune supposition en cas de passerelles multiples ou de route inconnue.
- Icône native AW/DL (opaque UP, atténuée DOWN, ? inconnu), mode court facultatif, trois colonnes réseau, AWDL et service.
- Démon C au démarrage, menu Swift/AppKit à la connexion avec réglage indépendant. Événements de routage, intervalle minimal 250 ms, contrôle de secours 5 s.
- L'administrateur de la console active change de mode sans ressaisir le mot de passe. Les processus du même utilisateur disposent aussi de ce droit limité ; le menu ne tourne pas en root.
- PKG universel Apple Silicon/Intel, désinstalleur séparé ; aucune dépendance d'exécution tierce, télémétrie, modification SUID ou SIP.

**Masquer l’icône de la barre des menus** ne modifie ni le service, ni le mode, ni le démarrage à la connexion, sans autorisation administrateur. Le réglage est conservé au démarrage de session et lors des mises à jour ; l’actualisation de l’affichage est suspendue. Rouvrez AWDL Manager depuis Applications ou Spotlight pour réafficher l’icône. Pour arrêter le service, quittez AWDL Manager.

**Show Mode in Menu Bar** et **Start Menu at Login** sont des éléments de menu natifs cochables. Une coche indique l’activation ; sélectionner l’élément change son état. Le second lit et vérifie le réglage launchd de connexion de l’utilisateur, sans contrôler le service système. En cas d’état inconnu, il est indisponible. Aucun sondage périodique supplémentaire ; les réglages sont conservés. La capture montre v0.3.2 ; obtenir v0.3.3 via CI avant publication.

## Installation et mise à jour
Cible de compilation macOS 13+, essais physiques sur un seul Mac Apple Silicon. Pas de signature Developer ID ni de notarisation. Vérifier le code source, ne pas désactiver Gatekeeper ou SIP.

Télécharger les PKG et SHA256SUMS.txt depuis [Releases](https://github.com/yfsfan/AWDL-Manager/releases) ou [CI](https://github.com/yfsfan/AWDL-Manager/actions). `shasum -a 256 -c SHA256SUMS.txt` vérifie l'intégrité, pas l'identité. Ouvrir `AWDL-Manager-0.3.3-preview.pkg` et s'authentifier. Installation neuve en Automatic. Mise à jour sur une installation PKG v0.2/v0.3 saine à détection automatique : arrêt et relance du menu si possible, conservation du mode et des réglages de connexion. Quitter les menus des autres utilisateurs ; installations CLI, personnalisées, incomplètes ou désactivées exclues. Sauvegarder avant ; ouvrir l'app dans Applications si nécessaire.

## Utilisation, compilation et désinstallation
Ouvrez le menu et maintenez Option (⌥) enfoncée pour remplacer Open Project par Copy Diagnostics.

Copy Diagnostics copie des états à la demande sans journaux bruts, noms d'utilisateur ni IP. Quitter AWDL Manager arrête le démon et tente de rétablir AWDL.
Avec Xcode Command Line Tools, exécuter `make test` et `make pkg` sans privilèges (build/dist/). CLI, routes personnalisées et récupération : [guide complet](../README.md).
Quitter tous les menus, ouvrir `AWDL-Manager-Uninstall-0.3.3-preview.pkg` (Install lance la désinstallation) ou exécuter `sudo /bin/bash uninstall.sh` depuis le code vérifié. Supprime les services et fichiers connus, tente de réactiver AWDL ; suppression exhaustive des préférences non garantie.


La fermeture et la réouverture après arrêt peuvent nécessiter une autorisation administrateur ; les changements de mode habituels restent sans authentification répétée. Le mode et les réglages de démarrage sont conservés. En cas d’échec, le menu reste accessible ; Start Service permet de réessayer. Démarrer le service avant une mise à jour.

## Limites
AirDrop, Sidecar et AirPlay pair à pair peuvent être affectés. Impossible d'empêcher toutes les tentatives de réactivation ou les pics de latence. Une route inconnue ne rétablit pas AWDL. Mise à jour normale, redémarrage, veille filaire, rejet d'un non-administrateur, désinstallation et réinstallation observés sur un Mac. Récupération après incident, autres machines/OS, multi-utilisateur et consommation à long terme restent à tester. Ni version stable ni produit audité.

Licence MIT. Sans affiliation avec Apple.
