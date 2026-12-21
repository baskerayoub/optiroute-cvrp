"""Deux paires alignées de part et d'autre du dépôt."""
import numpy as np
import pytest
from python.data_parser import Instance
from python.distance_matrix import matrice


@pytest.fixture
def petit():
    xy = np.array([(0, 0), (1, 0), (2, 0), (-1, 0), (-2, 0)])
    return Instance("Exemple", 2, 2, [1, 2, 3, 4, 5], xy, [0, 1, 1, 1, 1], matrice(xy, "EUC_2D"))
