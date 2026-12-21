"""Optimalité par énumération, reproductibilité et états de SCIP."""
from itertools import permutations
import pytest
from python import clarke_wright, alns, branch_and_cut
from python.data_parser import charger, REGISTRE
from python.validation import verifier
from python.metrics import mesurer


@pytest.mark.parametrize("methode", [clarke_wright, alns, branch_and_cut])
def test_quatre_clients(petit, methode):
    # Deux véhicules de capacité deux imposent une coupe après deux clients.
    opt = min(verifier(petit, [[0,a,b,0],[0,c,d,0]])["distance"]
              for a,b,c,d in permutations(petit.clients))
    r = mesurer(petit, "Test", methode.resoudre)
    assert r["distance"] == opt == 8
    assert r["temps_s"] > 0 and r["memoire_mo"] > 0 and r["reference"] is None
    if methode == branch_and_cut:
        assert r["preuve"] and r["statut"] == "OPTIMAL" and r["borne"] == 8
        assert r["gap_scip_pct"] == 0


@pytest.mark.parametrize("nom", REGISTRE)
def test_algorithmes(nom):
    p = charger(nom)
    cw = clarke_wright.resoudre(p)
    a = alns.resoudre(p, 35, 17)
    assert a == alns.resoudre(p, 35, 17)
    assert a["distance"] <= cw["distance"]
    assert cw["nb_fusions"] == len(p.clients)-cw["nb_standard"]
    assert sum(o["selections"] for o in a["operateurs"]) == 70
    valeurs = [x["meilleur"] for x in a["historique"]]
    assert valeurs == sorted(valeurs, reverse=True)
    for r in (cw, a):
        assert verifier(p, r["routes"], r["distance"])["realisable"]


def test_limite():
    r = branch_and_cut.resoudre(charger("A-n32-k5"), 1e-6)
    assert r["statut"] == "TIME_LIMIT" and not r["preuve"]
    assert r["distance"] == r["incumbent"]


def test_sans_solution(petit):
    petit.Q = 3
    petit.q = [0,2,2,2,1]
    r = branch_and_cut.resoudre(petit)
    assert r["statut"] == "INFEASIBLE" and not r["realisable"]
    assert r["distance"] is None and r["incumbent"] is None and not r["preuve"]


@pytest.mark.parametrize("fonction,params", [
    (alns.resoudre, {"iterations":0}), (alns.resoudre, {"temperature":-1}),
    (alns.resoudre, {"retrait":1.1}), (alns.resoudre, {"reaction":0}),
    (alns.resoudre, {"refroidissement":1.1}), (alns.resoudre, {"seed":-1}),
    (branch_and_cut.resoudre, {"threads":0}), (branch_and_cut.resoudre, {"gap":-1}),
    (branch_and_cut.resoudre, {"time_limit":0})])
def test_parametres(petit, fonction, params):
    with pytest.raises(ValueError):
        fonction(petit, **params)
