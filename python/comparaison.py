"""Rapproche les résultats mesurés et les colonnes expérimentales des publications."""
import csv
import json
from pathlib import Path
from .benchmark import DATA, RESULTATS, tableau


def litterature() -> list[dict]:
    """Préserve la qualification des comparaisons et les liens directs."""
    with (DATA / "literature_results.csv").open(encoding="utf-8-sig", newline="") as f:
        lignes = list(csv.DictReader(f))
    for r in lignes:
        for k in ("resultat", "annee", "vehicules", "tableau"):
            r[k] = int(r[k])
        r["temps_s"] = float(r["temps_s"]) if r["temps_s"] else None
    return lignes


def comparer(dossier: Path = RESULTATS) -> list[dict]:
    """Croise les méthodes en précisant le choix du meilleur essai ALNS."""
    mesures = json.loads((dossier / "benchmark_results.json").read_text("utf-8"))["resultats"]
    lignes = []
    for a in litterature():
        for methode in ("Clarke-Wright", "Branch-and-Cut", "ALNS"):
            candidats = [r for r in mesures if r["instance"] == a["instance"]
                         and r["algorithme"] == methode]
            r = min(candidats, key=lambda t:t["distance"] if t["realisable"] else float("inf"))
            diff = None
            if a["comparabilite"] == "Coûts comparables" and r["realisable"]:
                diff = 100*(r["distance"]-a["resultat"])/a["resultat"]
            lignes.append(dict(instance=a["instance"], publication=a["algorithme"], publie=a["resultat"],
                               methode=methode if methode != "ALNS" else "ALNS (minimum)",
                               obtenu=r["distance"], reference=r["reference"], gap_pct=r["gap_pct"],
                               ecart_publication_pct=diff, auteurs=a["auteurs"], annee=a["annee"],
                               source=a["source"], tableau=a["tableau"], comparabilite=a["comparabilite"]))
    tableau(dossier / "comparaison_litterature.csv", lignes)
    return lignes


if __name__ == "__main__":
    comparer()
