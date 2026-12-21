"""Vérifications de la campagne enregistrée et des objets destinés à R."""
import csv
import json
import pytest
from python.benchmark import RESULTATS, statistiques
from python.data_parser import charger, REGISTRE
from python.shiny_bridge import (get_benchmark_results, get_literature_results, get_saved_run,
                                 run_alns, validate_solution)
from python.validation import verifier


def test_archives():
    bilan = get_benchmark_results()
    assert len(bilan["resultats"]) == 36
    for x in bilan["resultats"]:
        f = RESULTATS / "routes" / (x["fichier"] + ".json")
        r = json.loads(f.read_text(encoding="utf-8"))
        assert r["statut"] == x["statut"]
        if r["realisable"]:
            verifier(charger(r["instance"]), r["routes"], x["distance"])
            assert x["gap_pct"] == pytest.approx(100*(x["distance"]-x["reference"])/x["reference"])
        if x["algorithme"] == "ALNS":
            with (RESULTATS / "convergence" / (x["fichier"]+".csv")).open(encoding="utf-8-sig") as flux:
                historique = list(csv.DictReader(flux))
            assert len(historique) == x["iterations_effectuees"]+1
            assert int(historique[-1]["meilleur"]) == x["distance"]


@pytest.mark.parametrize("nom", REGISTRE)
def test_graines(nom):
    b = get_benchmark_results()
    essais = [x for x in b["resultats"] if x["instance"] == nom and x["algorithme"] == "ALNS"]
    assert [x["seed"] for x in essais] == list(range(42,52))
    assert statistiques(essais) in b["statistiques"]
    assert get_saved_run(nom, "ALNS")["distance"] == statistiques(essais)["minimum"]
    assert any(x["instance"] == nom and x["comparabilite"]=="Coûts comparables"
               for x in get_literature_results())


def test_pont():
    r = run_alns("A-n32-k5", 10, 123, runs=2)
    assert r["distance"] == min(e["distance"] for e in r["essais"])
    assert validate_solution(r["instance"], r["routes"])["realisable"]
    assert not validate_solution(r["instance"], [[0,1.5,0]])["realisable"]
    with pytest.raises(ValueError):
        run_alns("A-n32-k5", 5, 1, runs=0)
