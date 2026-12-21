"""Formulation agrégée à un flux, équivalente au modèle pédagogique."""
from pyscipopt import Model, quicksum
from .data_parser import Instance


def construire(p: Instance) -> tuple[Model, dict, dict]:
    """Crée un MILP quadratique en nombre de variables, linéaire en expressions."""
    m = Model(p.nom)
    m.hideOutput()
    sommets = range(len(p.q))
    voisins = {i: [j for j in sommets if i != j and p.q[i]+p.q[j] <= p.Q] for i in sommets}
    arcs = [(i, j) for i in sommets for j in voisins[i]]
    z = {(i, j): m.addVar(vtype="B", obj=int(p.d[i, j])) for i, j in arcs}
    f = {(i, j): m.addVar(lb=0, ub=p.Q if j else 0) for i, j in arcs}
    for i in sommets:
        degre = p.k if i == 0 else 1
        m.addCons(quicksum(z[i, j] for j in voisins[i]) == degre)
        m.addCons(quicksum(z[j, i] for j in voisins[i]) == degre)
        if i:
            m.addCons(quicksum(f[j, i]-f[i, j] for j in voisins[i]) == p.q[i])
        for j in voisins[i]:
            if j:
                m.addCons(f[i, j] >= p.q[j]*z[i, j])
                m.addCons(f[i, j] <= (p.Q-p.q[i])*z[i, j])
            if 0 < i < j:
                m.addCons(z[i, j] + z[j, i] <= 1)
    return m, z, f


def initialiser(p: Instance, m: Model, z: dict, f: dict, routes: list) -> bool:
    """Charge le camion avec la somme à livrer sur chaque tournée initiale."""
    sol = m.createSol()
    for r in routes:
        reste = sum(p.q[i] for i in r)
        for i, j in zip(r, r[1:]):
            m.setSolVal(sol, z[i, j], 1)
            m.setSolVal(sol, f[i, j], reste)
            reste -= p.q[j]
    return bool(m.addSol(sol))
