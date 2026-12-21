"""Lecture du format CVRPLIB et contrôle séparé des solutions publiées."""
from dataclasses import dataclass
import json
from pathlib import Path
import re
import numpy as np
from .download_data import DATA, REGISTRE, SITE
from .distance_matrix import matrice, exporter


@dataclass
class Instance:
    """Le dépôt interne est 0. Les identifiants VRP restent disponibles dans ids."""
    nom: str
    k: int
    Q: int
    ids: list[int]
    xy: np.ndarray
    q: list[int]
    d: np.ndarray
    convention: str = "EUC_2D"

    @property
    def clients(self) -> range:
        return range(1, len(self.q))


def lire(fichier: Path) -> Instance:
    """Lit uniquement les données du problème. Les commentaires sont ignorés."""
    entete, coords, demandes, depots = {}, {}, {}, []
    section = ""
    for brut in fichier.read_text(encoding="utf-8-sig").splitlines():
        ligne = brut.strip()
        if not ligne:
            continue
        if ligne == "EOF":
            break
        if ligne.endswith("_SECTION"):
            section = ligne
        elif not section:
            cle, valeur = ligne.split(":", 1)
            if cle.strip() != "COMMENT":
                entete[cle.strip()] = valeur.strip()
        elif section == "NODE_COORD_SECTION":
            i, x, y = ligne.split()
            if int(i) in coords:
                raise ValueError("Identifiant de sommet répété.")
            coords[int(i)] = (float(x), float(y))
        elif section == "DEMAND_SECTION":
            i, demande = map(int, ligne.split())
            if i in demandes:
                raise ValueError("Demande répétée.")
            demandes[i] = demande
        elif section == "DEPOT_SECTION":
            depots.extend(map(int, ligne.split()))
        else:
            raise ValueError(f"Section non reconnue {section}")
    n, Q = int(entete["DIMENSION"]), int(entete["CAPACITY"])
    nom = entete["NAME"]
    match = re.fullmatch(r"[A-Za-z]+-n(\d+)-k(\d+)", nom)
    if (not match or int(match[1]) != n or entete["TYPE"] != "CVRP" or
            len(depots) != 2 or depots[1] != -1 or depots[0] not in coords or
            set(coords) != set(demandes) or len(coords) != n):
        raise ValueError("En-tête, dépôt ou dimension incohérents.")
    k = int(match[2])
    ids = [depots[0], *sorted(set(coords) - {depots[0]})]
    xy = np.array([coords[i] for i in ids])
    q = [demandes[i] for i in ids]
    if not 0 < k < n or q[0] or any(not 0 < v <= Q for v in q[1:]) or sum(q) > k*Q:
        raise ValueError("Vérifier les capacités et les demandes.")
    convention = entete["EDGE_WEIGHT_TYPE"]
    return Instance(nom, k, Q, ids, xy, q, matrice(xy, convention), convention)


def charger(nom: str) -> Instance:
    """Restreint la lecture aux fichiers du catalogue."""
    if nom not in REGISTRE:
        raise ValueError("Instance inconnue.")
    p = lire(DATA / "instances" / (nom + ".vrp"))
    if p.nom != nom:
        raise ValueError("Nom de fichier incompatible avec son contenu.")
    return p


def reference(nom: str) -> tuple[list[list[int]], int]:
    """Les fichiers SOL des séries retenues utilisent les indices des clients dès 1."""
    routes, cout = [], None
    for ligne in (DATA / "solutions" / (nom + ".sol")).read_text("utf-8").splitlines():
        if ligne.startswith("Route"):
            routes.append([0, *map(int, ligne.split(":")[1].split()), 0])
        elif ligne.startswith("Cost"):
            cout = int(ligne.split()[1])
        elif ligne.strip():
            raise ValueError("Ligne SOL inconnue.")
    if cout is None or not routes:
        raise ValueError("Référence incomplète.")
    return routes, cout


def preparer() -> list[dict]:
    """Reconstitue chaque coût sans faire appel aux méthodes de résolution."""
    from .validation import verifier
    sources = json.loads((DATA / "provenance.json").read_text("utf-8"))
    etudes = []
    for nom, (ident, n, k, Q, cout, preuve) in REGISTRE.items():
        p = charger(nom)
        routes, valeur = reference(nom)
        if ((len(p.clients), p.k, p.Q, valeur) != (n, k, Q, cout)
                or p.ids != list(range(1, n + 2))):
            raise ValueError("Désaccord avec le registre CVRPLIB.")
        verifier(p, routes, cout)
        exporter(p.d, DATA / "matrices" / (nom + ".csv"))
        etudes.append(dict(instance=nom, type="CVRP", dimension=n+1, clients=n,
                          vehicules=k, flotte="fixe", capacite=Q, demande=sum(p.q),
                          reference=cout, optimum_prouve=preuve, distance=p.convention,
                          depot_vrp=p.ids[0], source=f"{SITE}/plot/{ident}",
                          date=sources[nom + ".vrp"]["date"]))
    (DATA / "metadata.json").write_text(json.dumps(etudes, indent=2), encoding="utf-8")
    return etudes


if __name__ == "__main__":
    for info in preparer():
        print(info)
