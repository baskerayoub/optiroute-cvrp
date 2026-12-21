"""Interface directe pour reticulate. Aucune ressource SCIP ne traverse la frontière."""
import csv
from datetime import datetime
import json
from numbers import Real
from .benchmark import (ALNS, SCIP, RESULTATS, DATA, executer, enregistrer, tableau,
                        campagne, statistiques, resume)
from .data_parser import charger, REGISTRE
from .validation import verifier
from .branch_and_cut import entier
from .comparaison import litterature, comparer


def get_available_instances() -> list[str]:
    return list(REGISTRE)


def load_instance(instance_name: str) -> dict:
    """Fournit les deux identifiants afin d'éviter le décalage des indices."""
    p = charger(instance_name)
    meta = json.loads((DATA / "metadata.json").read_text("utf-8"))
    info = next(x for x in meta if x["instance"] == p.nom)
    info["sommets"] = [dict(id=i, vrp=p.ids[i], x=float(x), y=float(y), demande=p.q[i],
                            type="Dépôt" if not i else "Client") for i, (x, y) in enumerate(p.xy)]
    return info


def get_distance_matrix(instance_name: str) -> list[list[int]]:
    return charger(instance_name).d.tolist()


def run_exact(instance_name: str, time_limit: float = 20, gap: float = 0,
              threads: int = 1, seed: int = 42) -> dict:
    return executer(instance_name, "Branch-and-Cut", dict(time_limit=time_limit, gap=gap,
                                                         threads=threads, seed=seed))


def run_clarke_wright(instance_name: str) -> dict:
    return executer(instance_name, "Clarke-Wright", {})


def run_alns(instance_name: str, iterations: int = 600, seed: int = 42,
             runs: int = 1, **options) -> dict:
    """Conserve l'historique et les opérateurs de la meilleure trajectoire."""
    nb = entier(runs, 1, 100)
    seed = entier(seed, 0, 2147483647-nb+1)
    serie, meilleur = [], None
    for i in range(nb):
        r = executer(instance_name, "ALNS", ALNS | options | dict(iterations=iterations, seed=seed+i))
        serie.append(resume(r))
        if meilleur is None or (r["realisable"] and
                                (not meilleur["realisable"] or r["distance"] < meilleur["distance"])):
            meilleur = r
    meilleur.update(essais=serie, statistiques=statistiques(serie),
                    temps_cumule_s=sum(x["temps_s"] for x in serie))
    return meilleur


def run_all_algorithms(instance_name: str, parameters: dict | None = None) -> list[dict]:
    options = parameters or {}
    return [run_clarke_wright(instance_name), run_exact(instance_name, **options.get("scip", {})),
            run_alns(instance_name, **options.get("alns", {}))]


def nouveau_dossier() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S_%f")


def run_benchmark(parameters: dict | None = None) -> dict:
    """Préserve la campagne scientifique fournie lors des essais interactifs."""
    dossier = RESULTATS / "campagnes" / nouveau_dossier()
    options = dict(parameters or {})
    if "alns" in options:
        options["alns"] = dict(options["alns"])
        if "runs" in options["alns"]:
            options["runs"] = options["alns"].pop("runs")
    bilan = campagne(options, dossier)
    comparer(dossier)
    return bilan


def get_benchmark_results() -> dict:
    return json.loads((RESULTATS / "benchmark_results.json").read_text("utf-8"))


def get_literature_results() -> list[dict]:
    return litterature()


def get_saved_run(instance_name: str, algorithme: str) -> dict:
    """Restaure un résultat validé de la campagne pour la première ouverture."""
    lignes = [x for x in get_benchmark_results()["resultats"]
              if x["instance"] == instance_name and x["algorithme"] == algorithme]
    if not lignes:
        raise ValueError("Aucune mesure pour cette sélection.")
    cle = min(lignes, key=lambda x:x["distance"] if x["realisable"] else float("inf"))["fichier"]
    r = json.loads((RESULTATS / "routes" / (cle+".json")).read_text("utf-8"))
    if r["realisable"]:
        verifier(charger(instance_name), r["routes"], r["distance"])
    if algorithme == "ALNS":
        with (RESULTATS / "convergence" / (cle+".csv")).open(encoding="utf-8-sig") as f:
            r["historique"] = [{k:int(v) for k, v in x.items()} for x in csv.DictReader(f)]
        r.update(essais=lignes, statistiques=statistiques(lignes),
                 temps_cumule_s=sum(x["temps_s"] for x in lignes))
    return r


def validate_solution(instance_name: str, routes: list) -> dict:
    """Accepte les nombres R entiers même stockés en double, sans troncature."""
    p = charger(instance_name)
    try:
        chemins = [[entier(i, 0, len(p.q)-1) for i in r] for r in routes]
        return verifier(p, chemins)
    except (ValueError, TypeError, OverflowError) as erreur:
        return dict(realisable=False, erreur=str(erreur))


def lancer(instance_name: str, algorithme: str, parameters: dict) -> list[dict]:
    """Point d'entrée du processus R de calcul. Persiste chaque expérience locale."""
    if algorithme == "Tous":
        lignes = run_all_algorithms(instance_name, parameters)
    elif algorithme == "ALNS":
        lignes = [run_alns(instance_name, **parameters["alns"])]
    elif algorithme == "Branch-and-Cut":
        lignes = [run_exact(instance_name, **parameters["scip"])]
    elif algorithme == "Clarke-Wright":
        lignes = [run_clarke_wright(instance_name)]
    else:
        raise ValueError("Algorithme inconnu.")
    dossier = RESULTATS / "sessions" / nouveau_dossier()
    enregistrer(dossier / "calcul.json", lignes)
    tableau(dossier / "calcul.csv", [resume(r) for r in lignes])
    for r in lignes:
        if r.get("historique"):
            tableau(dossier / "convergence.csv", r["historique"])
            tableau(dossier / "essais.csv", r["essais"])
    return lignes
