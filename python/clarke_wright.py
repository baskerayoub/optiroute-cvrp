"""Clarke et Wright parallèle avec réparation distincte de la flotte."""
from itertools import combinations
from .data_parser import Instance
from .validation import verifier


def insertion(d: list, r: list[int], i: int) -> tuple[int, int]:
    """Renvoie le surcoût minimal et la position dans un chemin fermé."""
    return min((d[a][i]+d[i][b]-d[a][b], j) for j, (a, b) in enumerate(zip(r, r[1:]), 1))


def reparer(p: Instance, routes: list[list[int]]) -> tuple[list[list[int]], str]:
    """Redistribue les petites tournées puis essaie le rangement décroissant."""
    if len(routes) == p.k:
        return routes, "Aucune"
    d = p.d.tolist()
    while len(routes) > p.k:
        for petite in sorted(routes, key=lambda r: (sum(p.q[i] for i in r), len(r))):
            essai = [r.copy() for r in routes if r is not petite]
            charges = [sum(p.q[i] for i in r) for r in essai]
            for i in sorted(petite[1:-1], key=p.q.__getitem__, reverse=True):
                choix = [(insertion(d, r, i), j) for j, r in enumerate(essai)
                         if charges[j] + p.q[i] <= p.Q]
                if not choix:
                    break
                (_, pos), j = min(choix)
                essai[j].insert(pos, i)
                charges[j] += p.q[i]
            else:
                routes = essai
                break
        else:
            break
    if len(routes) == p.k:
        return routes, "Redistribution des petites tournées"
    # Dernier recours, affectation des plus fortes demandes en premier.
    for mode in ("proximité", "équilibrage", "remplissage"):
        essai, charges = [[0, 0] for _ in range(p.k)], [0]*p.k
        for t, i in enumerate(sorted(p.clients, key=p.q.__getitem__, reverse=True)):
            choix = []
            for j, r in enumerate(essai):
                if charges[j] + p.q[i] <= p.Q and (t >= p.k or t == j):
                    cout, pos = insertion(d, r, i)
                    rang = {"proximité": 0, "équilibrage": charges[j], "remplissage": -charges[j]}
                    choix.append((rang[mode], cout, j, pos))
            if not choix:
                break
            _, _, j, pos = min(choix)
            essai[j].insert(pos, i)
            charges[j] += p.q[i]
        else:
            return essai, "Reconstruction par " + mode
    return [], "Échec de la réparation"


def resoudre(p: Instance) -> dict:
    """Fusionne les extrémités compatibles par économies décroissantes."""
    s = p.d[:, [0]] + p.d[[0], :] - p.d
    s.flat[::len(s)+1] = 0
    groupes = {i: [i] for i in p.clients}
    proprietaire = list(range(len(p.q)))
    charges = p.q.copy()
    fusions = []
    for i, j in sorted(combinations(p.clients, 2), key=lambda ij: -s[ij]):
        if len(groupes) == p.k:
            break
        a, b = proprietaire[i], proprietaire[j]
        if a == b or charges[a] + charges[b] > p.Q:
            continue
        u, v = groupes[a], groupes[b]
        if i not in (u[0], u[-1]) or j not in (v[0], v[-1]):
            continue
        groupes[a] = (u if u[-1] == i else u[::-1]) + (v if v[0] == j else v[::-1])
        del groupes[b]
        charges[a] += charges[b]
        for client in v:
            proprietaire[client] = a
        fusions.append(dict(gauche=a, droite=b, i=i, j=j, economie=int(s[i, j]),
                            chemin=[0, *groupes[a], 0]))
    standard = [[0, *r, 0] for r in groupes.values()]
    routes, mode = reparer(p, standard)
    bilan = dict(economies=s.tolist(), fusions=fusions, nb_fusions=len(fusions),
                 nb_standard=len(standard), reparation=mode, preuve=False)
    if not routes:
        return dict(**bilan, statut="ECHEC_REPARATION", realisable=False, routes=[], distance=None)
    return dict(**bilan, statut="REALISABLE", **verifier(p, routes))
