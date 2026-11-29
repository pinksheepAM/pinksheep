#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────╮
# │  PinkSheep — installe la session Caelestia sur un PC          │
# │  déjà sous PinkSheep. Rien n'est retiré : la session          │
# │  « PinkSheep classique » reste disponible.                    │
# │                                                              │
# │  sudo outils/activer-caelestia.sh                (en ligne)   │
# │  sudo outils/activer-caelestia.sh --depot-local DOSSIER       │
# │       (premier test, avec le dépôt construit sur ce PC)       │
# ╰──────────────────────────────────────────────────────────────╯
set -euo pipefail
ICI="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../versions.conf
source "$ICI/versions.conf"
[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"

LOCAL=""
if [[ "${1:-}" == --depot-local ]]; then
    source_depot="$(realpath "${2:?Indique le dossier du dépôt (_depot)}")"
    [[ -f "$source_depot/$DEPOT_NOM.db" ]] || { echo "Pas de dépôt dans $source_depot"; exit 1; }
    # pacman télécharge avec l'utilisateur « alpm », qui ne peut pas lire ton
    # dossier personnel : on copie le dépôt dans un endroit lisible par tous.
    LOCAL=/var/cache/pinksheep-depot
    rm -rf "$LOCAL"; mkdir -p "$LOCAL"
    cp -rL "$source_depot/." "$LOCAL/"
    chown -R root:root "$LOCAL"; chmod -R a+rX,go-w "$LOCAL"
    if id alpm >/dev/null 2>&1; then
        runuser -u alpm -- test -r "$LOCAL/$DEPOT_NOM.db" \
            || { echo "Le dépôt copié dans $LOCAL n'est pas lisible par pacman."; exit 1; }
    fi
fi

echo ":: Dépôt PinkSheep dans /etc/pacman.conf"
# Sauvegarde de l'original une seule fois (un 2e lancement ne l'écrase pas),
# et copie de l'état actuel : en cas d'échec, pacman.conf est remis comme avant.
[[ -e /etc/pacman.conf.avant-caelestia ]] || cp /etc/pacman.conf /etc/pacman.conf.avant-caelestia
AVANT="$(mktemp)"; cp /etc/pacman.conf "$AVANT"
REUSSI=0
remettre() {
    if [[ $REUSSI -eq 0 ]]; then
        cp "$AVANT" /etc/pacman.conf
        echo "[!] Échec : /etc/pacman.conf a été remis comme avant."
    fi
    rm -f "$AVANT"
}
trap remettre EXIT
sed -i "/^\[$DEPOT_NOM\]/,/^$/d" /etc/pacman.conf
# Placé APRÈS les dépôts officiels : un paquet officiel du même nom gagne toujours.
if [[ -n "$LOCAL" ]]; then
    printf '\n[%s]\nSigLevel = Optional TrustAll\nServer = file://%s\n\n' "$DEPOT_NOM" "$LOCAL" >> /etc/pacman.conf
else
    [[ "$CLE_EMPREINTE" != A_REMPLIR ]] || { echo "CLE_EMPREINTE manquante dans versions.conf"; exit 1; }
    curl -fsSL "$DEPOT_URL/cle-publique.asc" -o /tmp/pinksheep-cle.asc
    pacman-key --add /tmp/pinksheep-cle.asc
    pacman-key --lsign-key "$CLE_EMPREINTE"
    printf '\n[%s]\nSigLevel = Required DatabaseRequired\nServer = %s\n\n' "$DEPOT_NOM" "$DEPOT_URL" >> /etc/pacman.conf
fi

echo ":: Installation (avec mise à jour complète du système, comme toujours sur Arch)"
# Caelestia a besoin de pipewire-jack, qui remplace jack2. --ask 4 répondrait Oui
# à toutes les questions de la commande : on ne l'utilise que pour ce remplacement,
# à part, après la mise à jour complète (que tu peux relire et refuser).
if pacman -Qq jack2 >/dev/null 2>&1; then
    pacman -Syu
    echo "   jack2 est remplacé par pipewire-jack (le son passe par PipeWire)."
    pacman -S --needed --ask 4 pipewire-jack
fi
pacman -Syu --needed pinksheep-caelestia
REUSSI=1

echo ":: Vérification"
pinksheep-caelestia-verifier || true

cat <<'FIN'

C'est installé. Pour essayer :
  1. Déconnecte-toi (SUPER + Échap → Se déconnecter).
  2. En bas de l'écran de connexion, choisis « PinkSheep (Caelestia) ».
  3. Si quelque chose ne va pas, choisis « PinkSheep classique » : rien n'a été modifié.

Un instantané Timeshift est pris avant chaque mise à jour (PinkSheep 1.1.5) :
en cas de souci, sudo timeshift --restore.
FIN
