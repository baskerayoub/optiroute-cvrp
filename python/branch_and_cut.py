"""Branch-and-Cut de SCIP avec certificat séparé de la qualité empirique."""
from math import isfinite
from .clarke_wright import resoudre as clarke
from .data_parser import Instance
from .mathematical_model import construire, initialiser
from .validation import extraire, verifier


def entier(n: int, mini: int, maxi: int) -> int:
    """Refuse les troncatures silencieuses de paramètres."""
    if isinstance(n, bool) or int(n) != n or not mini <= n <= maxi:
        raise ValueError(f"Entier attendu entre {mini} et {maxi}.")
    return int(n)


def resoudre(p: Instance, time_limit: float = 15, gap: float = 0,
             threads: int = 1, seed: int = 42) -> dict:
    """La limite s'applique au temps solveur. Le chronomètre externe inclut le modèle."""
    if not 0 < time_limit <= 86400 or not 0 <= gap < 1:
        raise ValueError("Durée hors de ]0, 86400] ou tolérance hors de [0, 1[.")
    threads, seed = entier(threads, 1, 64), entier(seed, 0, 2147483647)
    m, z, f = construire(p)
    try:
        m.setRealParam("limits/time", float(time_limit))
        m.setRealParam("limits/gap", float(gap))
        m.setRealParam("limits/memory", 2048.0)
        m.setIntParam("parallel/maxnthreads", threads)
        m.setIntParam("lp/threads", threads)
        m.setIntParam("randomization/randomseedshift", seed)
        depart = clarke(p)
        amorce = depart["realisable"] and initialiser(p, m, z, f, depart["routes"])
        m.optimize()
        code = str(m.getStatus())
        statut = {"timelimit": "TIME_LIMIT", "gaplimit": "GAP_LIMIT",
                  "memlimit": "MEMORY_LIMIT"}.get(code, code.upper())
        def fini(v: float) -> float | None:
            return float(v) if isfinite(v) and not m.isInfinity(abs(v)) else None

        r = dict(statut=statut, preuve=False, amorce=amorce, borne=fini(m.getDualbound()),
                 noeuds=int(m.getNNodes()), temps_scip=m.getSolvingTime(),
                 incumbent=None, gap_scip_pct=None, routes=[], distance=None,
                 vehicules=None, realisable=False, solution="AUCUN_INCUMBENT")
        sol = m.getBestSol()
        if sol is not None:
            cout = float(m.getSolObjVal(sol))
            arcs = [ij for ij, x in z.items() if m.getSolVal(sol, x) > .5]
            r.update(verifier(p, extraire(arcs), cout))
            ecart = fini(m.getGap())
            r.update(incumbent=cout, solution="VALIDEE", preuve=code == "optimal",
                     gap_scip_pct=None if ecart is None else 100*ecart)
        return r
    finally:
        m.freeProb()
