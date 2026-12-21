"""Téléchargement sans modification des six originaux publiés par CVRPLIB."""
from datetime import date
import json
from pathlib import Path
from urllib.request import urlopen
from time import sleep

DATA = Path(__file__).resolve().parents[1] / "data"
SITE = "https://galgos.inf.puc-rio.br/cvrplib/en"
# Identifiant, clients, véhicules, capacité, coût et preuve dans la table officielle.
REGISTRE = {
    "A-n32-k5": (4, 31, 5, 100, 784, True),
    "A-n80-k10": (31, 79, 10, 100, 1763, True),
    "M-n151-k12": (72, 150, 12, 200, 1015, True),
}


def telecharger() -> None:
    """Complète le dépôt local et conserve les dates de collecte par fichier."""
    journal = DATA / "provenance.json"
    infos = json.loads(journal.read_text("utf-8")) if journal.exists() else {}
    for nom, (cle, *_) in REGISTRE.items():
        for dossier, suffixe, type_doc in (("instances", "vrp", "instance"), ("solutions", "sol", "bks")):
            cible = DATA / dossier / f"{nom}.{suffixe}"
            if cible.exists():
                continue
            cible.parent.mkdir(parents=True, exist_ok=True)
            lien = f"{SITE}/download/{type_doc}/{cle}"
            for essai in range(3):
                try:
                    with urlopen(lien, timeout=35) as reponse:
                        contenu = reponse.read()
                    if (b"NODE_COORD_SECTION" if suffixe == "vrp" else b"Route") not in contenu:
                        raise ValueError(f"Document inattendu pour {nom}")
                    break
                except (OSError, ValueError):
                    if essai == 2:
                        raise
                    sleep(2)
            cible.write_bytes(contenu)
            infos[cible.name] = {"source": lien, "date": date.today().isoformat()}
            journal.write_text(json.dumps(infos, indent=2), encoding="utf-8")
            print(cible.name, len(contenu), "octets")


if __name__ == "__main__":
    telecharger()
