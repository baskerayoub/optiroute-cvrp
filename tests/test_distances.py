"""Contrôles des données et du coût de référence."""
import numpy as np
import pytest
from python.data_parser import charger, reference, REGISTRE, lire
from python.distance_matrix import matrice
from python.validation import verifier


@pytest.mark.parametrize("nom,demande", list(zip(REGISTRE, (410, 942, 2235))))
def test_origine(nom, demande):
    p = charger(nom)
    _, n, k, Q, cout, prouve = REGISTRE[nom]
    assert (len(p.q), p.k, p.Q, sum(p.q)) == (n+1, k, Q, demande)
    assert p.ids == list(range(1, n+2)) and p.q[0] == 0
    assert p.d.shape == (n+1, n+1) and (p.d >= 0).all()
    assert np.array_equal(p.d.T, p.d) and not np.any(p.d.diagonal())
    routes, valeur = reference(nom)
    assert prouve and valeur == cout == verifier(p, routes)["distance"]
    assert cout == verifier(p, routes, direct=False)["distance"]


def test_arrondi():
    assert matrice([[0, 0], [1.5, 2]], "EUC_2D")[0, 1] == 3
    assert charger("A-n32-k5").d[0, 1] == 35
    with pytest.raises(ValueError):
        matrice([[0, 0]], "GEO")


def test_inconnu():
    with pytest.raises(ValueError):
        charger("../absent")
