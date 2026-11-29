# Nouveautés de PinkSheep

## PinkSheep 1.1.9 (29/11/2026)

Corrections trouvées en testant l'installation dans des machines virtuelles.

- Installation réparée : depuis la 1.1.8, une installation neuve depuis une clé échouait à l'avant-dernière étape (« Variables manquantes : f,f. ») et le PC ne démarrait pas. Les PC déjà installés n'étaient pas touchés.
- Instantanés en ext4 : le tout premier recopie tout le système (environ 15 Go). Il n'est maintenant pris que s'il reste au moins 10 Go libres après lui ; sinon un message explique pourquoi. Les suivants ne copient que ce qui a changé et demandent 3 Go libres. Avec btrfs (le choix par défaut), rien ne change.
- Menu de démarrage : « Options avancées » est vraiment en français après une installation.
- Son : pipewire-jack remplace jack2 sans la question « Supprimer jack2 ? [o/N] », qui annulait toute la mise à jour si on appuyait sur Entrée.
- hyprpm installé (Arch l'a sorti du paquet Hyprland). Les boutons des fenêtres restent indisponibles pour l'instant : leur module n'est pas encore compatible avec Hyprland 0.57.
- Fabrication de l'ISO plus sûre : elle s'arrête si un dossier système du PC est resté monté, et refuse les commandes d'installation que Calamares ne saurait pas lire.

## PinkSheep 1.1.8 (28/11/2026)

- Installation : plus d'instantané pris pendant l'installation (il prenait jusqu'à 12 Go sur un disque ext4 et bloquait ensuite les vrais instantanés).
- pinksheep-maj prend toujours son instantané, même si un autre a été pris dans l'heure. En mode ext4, le minimum de place libre passe de 15 à 10 Go.
- pinksheep-maj rappelle que sudo demande le mot de passe de ton compte (3 erreurs = 10 minutes d'attente).
- Menu de démarrage : « Options avancées » en français dès l'installation ; en BIOS, une vraie résolution au lieu de 800×600 ; l'aide du bas ne chevauche plus le menu.
- Le journal de l'installeur est gardé dans /var/log/pinksheep-installation.log.
- Diaporama de l'installeur : raccourcis des bureaux corrigés pour le clavier AZERTY.

## PinkSheep 1.1.7 (28/11/2026)

- Sécurité : les fichiers PinkSheep du système appartiennent de nouveau à l'administrateur (root). Jusqu'ici, une mise à jour les laissait à ton compte, ce qui permettait de les modifier sans mot de passe.
- pinksheep-maj prend un instantané du système avant de remplacer quoi que ce soit.
- Un PC installé depuis une ISO de test suit désormais la branche de cette ISO (avant, sa première mise à jour le remettait sur la version principale en perdant des fonctions).
- L'heure du PC se règle toute seule par internet.
- Menu de démarrage : entrées en français, sans les entrées techniques « EFI BootNext », et jusqu'à 6 entrées visibles sans faire défiler.

## PinkSheep 1.1.6 (28/11/2026)

- Correctif : l'instantané d'avant mise à jour ne se déclenche plus (en échouant) quand tu construis un paquet ou une ISO depuis ton PC. Il ne concerne que ton système.
- Construction de l'ISO : plus de mise à jour partielle du système, et l'en-tête de build.sh dit clairement ce qu'il installe.

## PinkSheep 1.1.5 (27/11/2026)

- Affichage à l'écran : le volume, le micro, la luminosité, Verr. Maj et Verr. Num s'affichent en bas de l'écran, aux couleurs de ton fond.
- Écran de verrouillage : il te prévient quand Verr. Maj est activé.
- Avant chaque mise à jour, un instantané du système est pris (Timeshift, sans tes fichiers personnels). Si une mise à jour casse quelque chose : sudo timeshift --restore. Les 3 derniers sont gardés.
- Heroic Games Launcher pour tes jeux Epic (installé une seule fois, en Flatpak).
- Sécurité : l'installeur et le style Hyprlust utilisent désormais des versions figées et vérifiées.

## PinkSheep 1.1.4 (27/11/2026)

- Barre des tâches dans la barre du haut : une icône par fenêtre ouverte. Clic sur l'appli active : elle se réduit ; clic sur une autre : elle s'affiche ; clic du milieu : elle se ferme.
- Réduire une fenêtre : SUPER + R (elle reste dans la barre des tâches, un clic la fait revenir).
- Boutons réduire / agrandir / fermer sur les fenêtres, aux couleurs de ton fond : à installer une fois avec pinksheep-boutons (quelques minutes). Double-clic sur la barre de titre : agrandir.

## PinkSheep 1.1.3 (27/11/2026)

- Écran de chargement : après le menu, un écran PinkSheep (mouton, titre rose, points animés) remplace les messages du système jusqu'à l'écran de connexion. Échap montre les messages ; pour les retrouver à chaque démarrage : sudo pinksheep-chargement --off.
- Le menu ne laisse plus passer les lignes « Chargement de Linux… ».

## PinkSheep 1.1.2 (27/11/2026)

- Démarrage : les messages « Chargement de Linux… » s'affichent dans une carte arrondie aux couleurs du thème, sous le mouton, au lieu d'un grand rectangle noir.

## PinkSheep 1.1.1 (27/11/2026)

- Menu de démarrage (GRUB) aux couleurs de PinkSheep : fond, mouton, menu arrondi, compte à rebours. Pour revenir au menu texte : sudo pinksheep-grub --texte (et sudo pinksheep-grub pour le remettre).
- Discover : correction du démarrage hors de Plasma (paquet qqc2-desktop-style).

## PinkSheep 1.1 « Solide » (27/11/2026)

- Mises à jour : une icône 󰚰 apparaît dans la barre quand il y a des mises à jour (système, applis, PinkSheep), en rouge si l'une corrige une faille connue. Un clic met tout à jour.
- Boutique d'applis : Discover est installé (lanceur : « Discover »), pour les applis Flatpak de Flathub. Il gère volontairement les Flatpak seulement : les paquets Arch restent mis à jour par maj, plus fiable.
- pinksheep-maj vérifie internet avant de télécharger et répare tout seul le DNS en panne.
- Bluetooth : les enceintes qui restaient muettes (Sony SRS-XB100…) marchent. Redémarre le PC une fois pour l'activer.
- Pare-feu activé : rien n'entre dans le PC sans y être invité.
- Installation : assistant Wi-Fi simple (choisir son réseau dans une liste), proposé tout seul avant l'installeur. Mot de passe administrateur séparé et 8 caractères minimum.
- Ménage : Zathura et Newsboat retirés (Okular reste le lecteur PDF).

## PinkSheep 1.0 (15/11/2026)

- Première version : Hyprland, couleurs automatiques depuis le fond d'écran, installeur graphique, écran de connexion PinkSheep, prise en charge NVIDIA.
