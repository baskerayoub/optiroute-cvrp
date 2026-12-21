"""Entrée en ligne de commande ou dans Spyder."""
from pathlib import Path
import argparse
import logging
import sys
if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from python.download_data import telecharger, REGISTRE
from python.data_parser import preparer
from python.shiny_bridge import lancer, run_benchmark
from python.benchmark import ALNS, SCIP, METHODES


def main() -> None:
    """Vérifie les données avant une résolution ou une campagne isolée."""
    parser = argparse.ArgumentParser(description="OptiRoute, résolution du CVRP")
    parser.add_argument("--instance", choices=REGISTRE, default=next(iter(REGISTRE)))
    parser.add_argument("--methode", choices=[*METHODES, "Tous"], default="Clarke-Wright")
    parser.add_argument("--benchmark", action="store_true", help="Nouvelle campagne de 36 essais")
    parser.add_argument("--limite", type=float, default=20.)
    parser.add_argument("--iterations", type=int, default=600)
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    telecharger()
    preparer()
    options = dict(scip=SCIP | dict(time_limit=args.limite), alns=ALNS | dict(iterations=args.iterations))
    if args.benchmark:
        print(run_benchmark(options)["statistiques"])
    else:
        for r in lancer(args.instance, args.methode, options):
            print(r["instance"], r["algorithme"], r["statut"], r["distance"], r["routes"])


if __name__ == "__main__":
    main()
