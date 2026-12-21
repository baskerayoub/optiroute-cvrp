"""Protocole reproductible. Un interpréteur neuf pour chaque mesure du banc d'essai."""
import csv
from datetime import datetime
import json
import logging
from pathlib import Path
from statistics import mean, median, stdev
import subprocess
import sys
from . import branch_and_cut, clarke_wright, alns
from .data_parser import charger, REGISTRE, DATA
from .metrics import mesurer, machine

RACINE = DATA.parent
RESULTATS = RACINE / "results"
METHODES = {"Clarke-Wright": clarke_wright.resoudre, "Branch-and-Cut": branch_and_cut.resoudre,
            "ALNS": alns.resoudre}
SCIP = dict(time_limit=20., gap=0., threads=1, seed=42)
ALNS = dict(iterations=600, seed=42, temperature=12., refroidissement=.993,
            retrait=.16, reaction=.25, patience=350)
CHAMPS = ("instance", "algorithme", "seed", "distance", "vehicules", "temps_s", "memoire_mo",
          "rss_initial_mo", "reference", "gap_pct", "realisable", "statut", "preuve", "borne",
          "incumbent", "gap_scip_pct", "noeuds", "temps_scip", "solution", "reparation",
          "iterations_effectuees", "ameliorations", "incomplets", "nb_fusions", "nb_standard")


def enregistrer(fichier: Path, objet: object) -> None:
    """Écrit un document JSON standard sans nombres non finis."""
    fichier.parent.mkdir(parents=True, exist_ok=True)
    fichier.write_text(json.dumps(objet, ensure_ascii=False, allow_nan=False, indent=2), "utf-8")


def tableau(fichier: Path, lignes: list[dict]) -> None:
    """Écrit le schéma complet, y compris les colonnes spécifiques à SCIP."""
    fichier.parent.mkdir(parents=True, exist_ok=True)
    if not lignes:
        return
    with fichier.open("w", newline="", encoding="utf-8-sig") as sortie:
        w = csv.DictWriter(sortie, fieldnames=list(lignes[0]))
        w.writeheader()
        w.writerows(lignes)


def statistiques(lignes: list[dict]) -> dict:
    """Dispersion d'échantillon sur les essais réalisables, taux sur tous les essais."""
    bons = [x for x in lignes if x["realisable"]]
    couts = [x["distance"] for x in bons]
    return dict(instance=lignes[0]["instance"], essais=len(lignes), minimum=min(couts, default=None),
                maximum=max(couts, default=None), moyenne=mean(couts) if couts else None,
                mediane=median(couts) if couts else None, ecart_type=stdev(couts) if len(couts)>1 else None,
                temps_moyen_s=mean(x["temps_s"] for x in lignes),
                memoire_moyenne_mo=mean(x["memoire_mo"] for x in lignes),
                taux_realisable_pct=100*len(bons)/len(lignes),
                meilleure_graine=min(bons, key=lambda x:x["distance"])["seed"] if bons else None)


def resume(r: dict) -> dict:
    return {cle: r.get(cle) for cle in CHAMPS}


def executer(nom: str, methode: str, parametres: dict) -> dict:
    """Calcule sans solution officielle. La référence est jointe après le chronométrage."""
    return mesurer(charger(nom), methode, METHODES[methode], **parametres)


def campagne(parametres: dict | None = None, dossier: Path = RESULTATS) -> dict:
    """Lance les séries en séquence, avec un nouveau processus par essai."""
    options = parametres or {}
    scip = SCIP | options.get("scip", {})
    alns_opts = ALNS | options.get("alns", {})
    nb = branch_and_cut.entier(options.get("runs", 10), 1, 100)
    meta = dict(date=datetime.now().astimezone().isoformat(), machine=machine(),
                scip=scip, alns=alns_opts, runs=nb)
    enregistrer(dossier / "conditions.json", meta)
    lignes, stats = [], []
    exe = Path(sys.prefix) / ("Scripts/python.exe" if sys.platform == "win32" else "bin/python")
    if not exe.exists():
        exe = Path(sys.executable)
    for nom in REGISTRE:
        serie = []
        plan = [("Clarke-Wright", {}), ("Branch-and-Cut", scip)] + [
            ("ALNS", alns_opts | {"seed": int(alns_opts["seed"])+i}) for i in range(nb)]
        for methode, cfg in plan:
            cle = f"{nom}_{methode}" + (f"_{cfg['seed']}" if methode == "ALNS" else "")
            logging.info("Calcul de %s", cle)
            enfant = subprocess.run([str(exe), "-m", "python.benchmark", nom, methode, json.dumps(cfg)],
                                    cwd=RACINE, capture_output=True, encoding="utf-8", errors="replace")
            if enfant.returncode:
                raise RuntimeError(f"Échec de {cle}\n{enfant.stderr[-1200:]}")
            r = json.loads(enfant.stdout)
            if methode == "ALNS":
                tableau(dossier / "convergence" / (cle+".csv"), r.pop("historique"))
                serie.append(r)
            r.pop("economies", None)
            r.pop("fusions", None)
            r["fichier"] = cle
            enregistrer(dossier / "routes" / (cle+".json"), r)
            lignes.append(resume(r) | {"fichier": cle})
            logging.info("Distance %s, durée %.4f s", r["distance"], r["temps_s"])
        stats.append(statistiques(serie))
        if stats[-1]["meilleure_graine"] is not None:
            enregistrer(dossier / "routes" / f"{nom}_meilleur.json",
                        min((x for x in serie if x["realisable"]), key=lambda x: x["distance"]))
    tableau(dossier / "benchmark_results.csv", lignes)
    tableau(dossier / "alns_statistics.csv", stats)
    bilan = dict(conditions=meta, resultats=lignes, statistiques=stats)
    enregistrer(dossier / "benchmark_results.json", bilan)
    return bilan


if __name__ == "__main__":
    if len(sys.argv) == 4:
        print(json.dumps(executer(sys.argv[1], sys.argv[2], json.loads(sys.argv[3])), allow_nan=False))
    else:
        logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
        campagne()
