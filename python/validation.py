"""Contrôles communs indépendants des objectifs des algorithmes."""
from math import floor, hypot
from numbers import Integral
from .data_parser import Instance


def verifier(p: Instance, routes: list[list[int]], objectif: float | None = None,
             *, direct: bool = True) -> dict:
    """Contrôle les chemins fermés et recalcule par coordonnées pour tout résultat final."""
    if len(routes) != p.k:
        raise ValueError("Nombre de véhicules incompatible avec la flotte fixe.")
    visites, charges, distances = [], [], []
    for r in routes:
        if any(isinstance(i, bool) or not isinstance(i, Integral) or not 0 <= i < len(p.q) for i in r):
            raise ValueError("Identifiant de sommet invalide.")
        if len(r) < 3 or r[0] != 0 or r[-1] != 0 or 0 in r[1:-1]:
            raise ValueError("Tournée vide, dépôt intermédiaire ou extrémité incorrecte.")
        visites.extend(r[1:-1])
        charge = sum(p.q[i] for i in r)
        if charge > p.Q:
            raise ValueError("Capacité dépassée.")
        charges.append(charge)
        if direct:
            distance = sum(floor(hypot(*(p.xy[i] - p.xy[j])) + .5) for i, j in zip(r, r[1:]))
        else:
            distance = sum(int(p.d[i, j]) for i, j in zip(r, r[1:]))
        distances.append(distance)
    if sorted(visites) != list(p.clients):
        raise ValueError("Client absent ou en double.")
    total = sum(distances)
    if objectif is not None and abs(total - objectif) > 1e-5:
        raise ValueError("Objectif incompatible avec les trajets.")
    return dict(routes=routes, vehicules=len(routes), charges=charges, distances=distances,
                distance=total, realisable=True)


def extraire(arcs: list[tuple[int, int]]) -> list[list[int]]:
    """Refuse les arcs orphelins, les embranchements et les cycles hors dépôt."""
    suite = {i: j for i, j in arcs if i}
    if len(suite) != sum(i != 0 for i, j in arcs):
        raise ValueError("Plusieurs successeurs.")
    routes = []
    for i, j in arcs:
        if i == 0:
            r = [0, j]
            while r[-1] != 0:
                if r[-1] not in suite:
                    raise ValueError("Chemin incomplet ou cyclique.")
                r.append(suite.pop(r[-1]))
            routes.append(r)
    if suite:
        raise ValueError("Sous-tour déconnecté.")
    return routes
