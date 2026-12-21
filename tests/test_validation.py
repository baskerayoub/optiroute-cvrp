"""Contre-exemples de circuits et de couvertures."""
import pytest
from python.validation import verifier, extraire


@pytest.mark.parametrize("routes", [
    [[0,1,2,0]], [[0,1,2,0],[0,3,3,0]], [[0,1,0],[0,3,4,0]],
    [[1,2,0],[0,3,4,0]], [[0,1,2],[0,3,4,0]], [[0,1,0,2,0],[0,3,4,0]],
    [[0,1,2,3,0],[0,4,0]], [[0,1,2,0],[0,3,5,0]], [[0,1,2,0],[0,0]]
])
def test_rejet(petit, routes):
    with pytest.raises(ValueError):
        verifier(petit, routes)


def test_sous_tour():
    with pytest.raises(ValueError, match="Sous-tour"):
        extraire([(0,1),(1,0),(2,3),(3,2)])


def test_cout(petit):
    routes = [[0,1,2,0],[0,4,3,0]]
    assert verifier(petit, routes)["distances"] == [4,4]
    with pytest.raises(ValueError):
        verifier(petit, routes, 7)
