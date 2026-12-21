"""Distances TSPLIB et export avec indices internes explicites."""
from pathlib import Path
import csv
import numpy as np


def matrice(points: np.ndarray, convention: str) -> np.ndarray:
    """Calcule la distance arrondie par arc, y compris le dépôt."""
    if convention != "EUC_2D":
        raise ValueError("Seule la convention EUC_2D est prise en charge.")
    xy = np.asarray(points, dtype=float)
    if xy.ndim != 2 or xy.shape[1] != 2 or not np.isfinite(xy).all():
        raise ValueError("Coordonnées cartésiennes incorrectes.")
    delta = xy[:, None, :] - xy[None, :, :]
    d = np.floor(np.hypot(delta[:, :, 0], delta[:, :, 1]) + 0.5).astype(np.int64)
    if (d.shape != (len(xy), len(xy)) or (d < 0).any() or d.diagonal().any()
            or not np.array_equal(d, d.T)):
        raise ValueError("Matrice de distances incohérente.")
    return d


def exporter(d: np.ndarray, fichier: Path) -> None:
    """Les en-têtes correspondent aux identifiants utilisés dans les tournées."""
    fichier.parent.mkdir(parents=True, exist_ok=True)
    with fichier.open("w", newline="", encoding="utf-8") as f:
        table = csv.writer(f)
        table.writerow(["sommet", *range(len(d))])
        table.writerows([i, *ligne] for i, ligne in enumerate(d))
