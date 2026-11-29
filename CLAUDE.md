# PinkSheep : règles de l'atelier

PinkSheep est la distro perso d'Irfane (base Arch Linux, Hyprland 0.57+ en config Lua). C'est son OS principal et son atelier : un endroit où il donne vie à ses idées sans peur de tout casser. Ces règles s'appliquent à **chaque** modification, sur toutes les branches.

## 1. Sécurité : ne pas refaire les erreurs d'Omarchy

Omarchy a livré des failles graves : groupe `docker` donnant root à tout programme, titres de vidéos et notifications capables d'exécuter du bash, thèmes tiers exécutant du code, Kitty pilotable à distance. Leur cause : des scripts bash écrits vite (souvent par IA) qui traitaient du texte venu de l'extérieur sans précaution, et des réglages « pratiques » qui ouvraient des portes. PinkSheep est construit de la même façon (beaucoup de bash écrit par une IA), donc le même risque existe ici.

- **Aucun réglage « pratique » qui affaiblit la sécurité par défaut.** Pas de groupe équivalent à root (`docker`…), pas de règle `sudo` sans mot de passe (`NOPASSWD`), pas de `allow_remote_control` dans Kitty, pas de SSH actif, pas de port ouvert sans raison. Si une telle option est un jour utile, elle est **désactivée par défaut**, s'active à la main et affiche un avertissement qui explique le risque.
- **Le texte venu de l'extérieur n'est jamais du code.** Noms de fichiers, de fonds d'écran, de réseaux Wi-Fi (SSID), titres de vidéos, contenu des notifications, presse-papiers, sorties de programmes, réponses réseau : toujours entre guillemets (`"$var"`), jamais passés à `eval`, `bash -c`, `sh -c`, `hyprctl eval`, `notify-send` avec du balisage, ni insérés dans du Lua/QML/JSON généré sans échappement. Utiliser `--` avant les arguments venant de l'utilisateur. Penser au nom piège `$(touch /tmp/pwned)` à chaque fois.
- **Pas de code tiers exécuté sans contrôle.** Hyprlust, Caelestia, thèmes, modèles matugen, paquets AUR : versions et empreintes figées, rien qui exécute du contenu téléchargé, et le contenu tiers n'est jamais copié avec des droits root sans vérification.
- **Fichiers système à root.** Tout ce qui est sous `/usr/share/pinksheep`, `/usr/local/bin`, `/etc` appartient à `root:root` et n'est pas modifiable par l'utilisateur (leçon de la faille corrigée en 1.1.7). Un script lancé avec `sudo` ne lit jamais un fichier modifiable par l'utilisateur.
- **Chaque correctif de sécurité est annoncé clairement** dans les notes de version, avec ce qui était exposé et ce qu'il faut faire.
- L'avertissement « projet en test, pas encore audité » reste en haut du `LISEZMOI.md` tant que l'audit de sécurité n'est pas terminé.

## 2. Tester avant de publier

- `shellcheck -S warning` sur tout script modifié, `bash -n`, validation de la config Hyprland.
- Ce qui touche l'installation, le démarrage, les mises à jour ou la sécurité est testé **en VM** (QEMU dans `~/atelier`, disques jetables) avant d'arriver sur main. Jamais de vrai disque passé à QEMU.
- Pour la sécurité : faire relire par un agent qui n'a pas écrit le code, et ajouter des **tests pièges** (fichier, Wi-Fi ou notification au nom malveillant : rien ne doit s'exécuter).
- Les comptes rendus de test disent tout, y compris les échecs, au format : (a) ce qu'on voulait faire, (b) ce qui a échoué avec le message exact, (c) la cause, (d) la solution essayée, (e) le résultat.

## 3. Branches et façon de travailler

- **main** = ce que reçoivent les PC installés (celui d'Irfane et celui de son pote) via `pinksheep-maj`. N'y vont que des changements testés.
- Les gros projets (Caelestia, Paramètres PinkSheep, assistant IA, icônes) vivent sur leurs propres branches et passent par `integration-1.2` avant main. Caelestia ne va pas sur main avant d'avoir été testé.
- Règle « anti-usine à gaz » : ne corriger que ce qui gêne vraiment, ne pas ajouter de fonction que personne n'a demandée.
- C'est Irfane qui lance lui-même les commandes `sudo` ; ne rien installer sur son système sans le lui dire.
- Rien n'est poussé sur GitHub sans le dire à Irfane.

## 4. Parler à Irfane

- En français, simplement, comme à quelqu'un qui apprend : expliquer **pourquoi** on fait chaque étape, pas seulement la commande.
- Dire clairement ce qui a été testé pour de vrai et ce qui ne l'a été qu'en simulation.
