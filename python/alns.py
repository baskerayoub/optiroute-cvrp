"""Recherche adaptative à grands voisinages et acceptation par recuit simulé."""
from math import exp, isfinite
from random import Random
from .branch_and_cut import entier
from .clarke_wright import insertion, resoudre as clarke
from .data_parser import Instance
from .validation import verifier

RETRAITS = ("Aléatoire", "Coût marginal", "Proximité")
INSERTIONS = ("Gloutonne", "Regret 2", "Regret 3")


def detruire(p: Instance, d: list, routes: list, nb: int, mode: str, rng: Random) -> set[int]:
    """Sélectionne des clients au hasard, coûteux ou proches d'une graine."""
    if mode == RETRAITS[0]:
        return set(rng.sample(p.clients, nb))
    if mode == RETRAITS[1]:
        scores = [(d[a][i]+d[i][b]-d[a][b], rng.random(), i)
                  for r in routes for a, i, b in zip(r, r[1:], r[2:])]
        return {i for _, _, i in sorted(scores, reverse=True)[:nb]}
    pivot = rng.choice(p.clients)
    return set(sorted(p.clients, key=lambda i: (d[pivot][i]+.3*abs(p.q[i]-p.q[pivot]),
                                                rng.random()))[:nb])


def reconstruire(p: Instance, d: list, routes: list, retires: set, mode: str) -> list | None:
    """Compare les meilleures positions par véhicule et recalcule les coûts modifiés."""
    rs = [[i for i in r if i not in retires] for r in routes]
    charges = [sum(p.q[i] for i in r) for r in rs]
    restants = sorted(retires)
    offres = {i: {} for i in restants}
    modifies = range(len(rs))
    ordre = INSERTIONS.index(mode) + 1
    while restants:
        vides = {j for j, r in enumerate(rs) if len(r) == 2}
        candidats = []
        for i in restants:
            for j in modifies:
                if charges[j] + p.q[i] <= p.Q:
                    cout, pos = insertion(d, rs[j], i)
                    offres[i][j] = (cout, j, pos)
                else:
                    offres[i].pop(j, None)
            choix = sorted(v for j, v in offres[i].items()
                           if len(vides) < len(restants) or j in vides)
            if not choix:
                return None
            cout, j, pos = choix[0]
            # Moins de k options : priorité aux clients les plus contraints.
            rarete = min(ordre, len(choix))
            regret = sum(v[0]-cout for v in choix[1:ordre])
            candidats.append((rarete, -regret, cout, i, j, pos))
        _, _, _, i, j, pos = min(candidats)
        rs[j].insert(pos, i)
        charges[j] += p.q[i]
        restants.remove(i)
        modifies = [j]
    return rs


def deux_opt(d: list, r: list) -> None:
    """Inverse des segments tant que deux arêtes peuvent être raccourcies."""
    while True:
        gain, a, b = 0, 0, 0
        for i in range(1, len(r)-2):
            x, y = r[i-1], r[i]
            for j in range(i+1, len(r)-1):
                u, v = r[j], r[j+1]
                delta = d[x][y]+d[u][v]-d[x][u]-d[y][v]
                if delta > gain:
                    gain, a, b = delta, i, j
        if not gain:
            return
        r[a:b+1] = r[a:b+1][::-1]


def resoudre(p: Instance, iterations: int = 600, seed: int = 42,
             temperature: float = 12, refroidissement: float = .993,
             retrait: float = .16, reaction: float = .25, patience: int = 350) -> dict:
    """Exécute une trajectoire autonome. Une patience nulle désactive l'arrêt anticipé."""
    iterations = entier(iterations, 1, 1000000)
    patience = entier(patience, 0, 1000000)
    rng = Random(entier(seed, 0, 2147483647))
    if not (0 < temperature and isfinite(temperature) and 0 < refroidissement <= 1
            and 0 < retrait <= 1 and 0 < reaction <= 1):
        raise ValueError("Température positive finie et taux dans ]0, 1] requis.")
    init = clarke(p)
    if not init["realisable"]:
        return dict(statut="ECHEC_INITIALISATION", realisable=False, routes=[], distance=None,
                    preuve=False, historique=[], operateurs=[], seed=seed)
    d = p.d.tolist()
    courant = meilleur = init["routes"]
    cout = record = init["distance"]
    historique = [dict(iteration=0, courant=cout, meilleur=record)]
    noms = RETRAITS + INSERTIONS
    poids = dict.fromkeys(noms, 1.)
    scores, essais, frequences = (dict.fromkeys(noms, 0) for _ in range(3))
    nb = max(1, int(len(p.clients)*retrait+.5))
    dernier = ameliorations = rejets = 0
    for t in range(1, iterations+1):
        a, b = (rng.choices(g, weights=[poids[x] for x in g])[0] for g in (RETRAITS, INSERTIONS))
        suppression = detruire(p, d, courant, nb, a, rng)
        candidat = reconstruire(p, d, courant, suppression, b)
        prime = 0
        if candidat is not None:
            for r in candidat:
                deux_opt(d, r)
            try:
                valeur = verifier(p, candidat, direct=False)["distance"]
            except ValueError:
                candidat = None
        if candidat is None:
            rejets += 1
        elif valeur <= cout or rng.random() < exp((cout-valeur)/max(temperature, 1e-9)):
            prime = 4 if valeur < cout else 1
            courant, cout = candidat, valeur
            if valeur < record:
                meilleur, record, dernier = courant, valeur, t
                ameliorations += 1
                prime = 10
        for op in (a, b):
            frequences[op] += 1
            essais[op] += 1
            scores[op] += prime
        temperature *= refroidissement
        historique.append(dict(iteration=t, courant=cout, meilleur=record))
        arret = bool(patience and t-dernier >= patience)
        if t % 25 == 0 or t == iterations or arret:
            for op in noms:
                if essais[op]:
                    poids[op] = max(.05, (1-reaction)*poids[op]+reaction*scores[op]/essais[op])
                essais[op] = scores[op] = 0
        if arret:
            break
    operateurs = [dict(famille="Retrait" if x in RETRAITS else "Insertion",
                       nom=x, poids=poids[x], selections=frequences[x]) for x in noms]
    return dict(**verifier(p, meilleur, record), seed=seed, historique=historique,
                ameliorations=ameliorations, operateurs=operateurs, incomplets=rejets,
                iterations_effectuees=t, statut="STAGNATION" if arret else "ITERATIONS",
                preuve=False, reparation=init["reparation"])
