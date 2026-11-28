#!/usr/bin/env python3
# PinkSheep — disque chiffré + clavier AZERTY.
#
# Au démarrage, GRUB demande la phrase de passe du disque chiffré, mais il lit
# le clavier comme un clavier américain (QWERTY) : en AZERTY, « azerty » arrive
# sous la forme « qwerty » et le disque ne s'ouvre pas.
#
# Ce module ajoute au disque une 2e clé : la phrase de passe telle que GRUB la
# reçoit quand on la tape sur un clavier AZERTY. On tape donc sa phrase
# normalement, et elle marche aussi bien dans GRUB que sous Linux.
#
# Ne bloque jamais l'installation : en cas de problème, il l'écrit dans le
# journal et laisse le disque tel quel.

import os
import subprocess
import tempfile

import libcalamares

# Touche AZERTY (fr) -> caractère reçu par un clavier américain sur la même touche.
# Seules les touches sans AltGr ni touche morte (^ ¨) sont connues, et pas
# la touche « * µ » à côté d'Entrée (son code varie selon les claviers).
_AZERTY = "²&é\"'(-è_çà)=azertyuiop$qsdfghjklmùwxcvbn,;:!" \
          "1234567890°+AZERTYUIOP£QSDFGHJKLM%WXCVBN?./§ "
_QWERTY = "`1234567890-=qwertyuiop]asdfghjkl;'zxcvbnm,./" \
          "!@#$%^&*()_+QWERTYUIOP}ASDFGHJKL:\"ZXCVBNM<>? "
TABLE = dict(zip(_AZERTY, _QWERTY))
assert len(_AZERTY) == len(_QWERTY)

VARIANTES_AZERTY = {"", "azerty", "oss", "latin9", "nodeadkeys",
                    "oss_nodeadkeys", "latin9_nodeadkeys"}


def pretty_name():
    return "Disque chiffré : clavier AZERTY au démarrage"


def traduire(phrase):
    """Phrase reçue par GRUB, ou None si un caractère n'est pas traduisible."""
    sortie = []
    for c in phrase:
        if c not in TABLE:
            return None
        sortie.append(TABLE[c])
    return "".join(sortie)


def ajouter_cle(device, phrase, nouvelle):
    with tempfile.NamedTemporaryFile("wb", delete=False, dir="/tmp") as f:
        os.chmod(f.name, 0o600)
        f.write(nouvelle.encode("utf-8"))
        fichier = f.name
    try:
        # Phrase actuelle sur l'entrée standard, nouvelle clé dans le fichier.
        # --iter-time 1000 : GRUB essaie les clés une par une, autant qu'il
        # ne mette pas trop longtemps sur celle-ci.
        r = subprocess.run(
            ["cryptsetup", "luksAddKey", "--batch-mode", "--iter-time", "1000",
             "--key-file=-", device, fichier],
            input=phrase.encode("utf-8"), capture_output=True, timeout=120)
        return r.returncode == 0, r.stderr.decode("utf-8", "replace").strip()
    finally:
        os.unlink(fichier)


def run():
    gs = libcalamares.globalstorage
    disposition = gs.value("keyboardLayout") or ""
    variante = gs.value("keyboardVariant") or ""
    if disposition != "fr" or variante not in VARIANTES_AZERTY:
        libcalamares.utils.debug("pinksheepazerty : clavier {}/{}, rien à faire".format(disposition, variante))
        return None

    for p in gs.value("partitions") or []:
        phrase = p.get("luksPassphrase") or ""
        device = p.get("device") or ""
        if not phrase or not device:
            continue
        nouvelle = traduire(phrase)
        if nouvelle is None:
            libcalamares.utils.warning(
                "pinksheepazerty : la phrase de passe de {} contient un caractère "
                "fait avec AltGr ou une touche morte ; au démarrage, il faudra la "
                "taper comme sur un clavier QWERTY.".format(device))
            continue
        if nouvelle == phrase:
            libcalamares.utils.debug("pinksheepazerty : {} identique en QWERTY".format(device))
            continue
        ok, erreur = ajouter_cle(device, phrase, nouvelle)
        if ok:
            libcalamares.utils.debug("pinksheepazerty : clé AZERTY ajoutée à {}".format(device))
        else:
            libcalamares.utils.warning("pinksheepazerty : échec sur {} : {}".format(device, erreur))
    return None
