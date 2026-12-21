"""Métrologie commune aux trois méthodes et renseignements sur la machine."""
from contextlib import suppress
from importlib.metadata import version
import os
import platform
import shutil
import subprocess
import sys
from threading import Event, Thread
from time import perf_counter
from typing import Callable
import psutil
from pyscipopt import Model
from .data_parser import Instance, REGISTRE
from .validation import verifier


def mesurer(p: Instance, nom: str, fonction: Callable, **options) -> dict:
    """Chronomètre initialisation, calcul et contrôle, hors lecture et sérialisation."""
    processus = psutil.Process()
    arret = Event()
    depart = processus.memory_info().rss
    pic = depart

    def sonder() -> None:
        nonlocal pic
        while not arret.wait(.01):
            pic = max(pic, processus.memory_info().rss)

    fil = Thread(target=sonder, daemon=True)
    fil.start()
    try:
        debut = perf_counter()
        r = fonction(p, **options)
        if r["realisable"]:
            verifier(p, r["routes"], r["distance"])
        duree = perf_counter() - debut
        pic = max(pic, processus.memory_info().rss)
    finally:
        arret.set()
        fil.join()
    ref = REGISTRE[p.nom][4] if p.nom in REGISTRE else None
    gap = 100*(r["distance"]-ref)/ref if ref and r["realisable"] else None
    return dict(**r, instance=p.nom, algorithme=nom, temps_s=duree, memoire_mo=pic/1e6,
                rss_initial_mo=depart/1e6, reference=ref, gap_pct=gap, parametres=options)


def machine() -> dict:
    """Décrit les versions et le matériel au moment du lancement."""
    cpu, r = platform.processor(), None
    if os.name == "nt":
        import winreg
        with suppress(OSError):
            with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE,
                                r"HARDWARE\DESCRIPTION\System\CentralProcessor\0") as cle:
                cpu = winreg.QueryValueEx(cle, "ProcessorNameString")[0].strip()
    from pathlib import Path
    executable = shutil.which("Rscript") or next(iter(sorted(
        Path(os.getenv("ProgramFiles", "C:/Program Files"), "R").glob("R-*/bin/Rscript.exe"),
        reverse=True)), None)
    if executable:
        with suppress(OSError, subprocess.SubprocessError):
            r = subprocess.check_output([str(executable), "--version"], stderr=subprocess.STDOUT,
                                        timeout=15).decode(errors="replace").strip()
    m = Model()
    return dict(cpu=cpu, coeurs_logiques=psutil.cpu_count(), ram_go=psutil.virtual_memory().total/1e9,
                ram_disponible_go=psutil.virtual_memory().available/1e9, systeme=platform.platform(),
                python=sys.version, R=r, SCIP=f"{m.getMajorVersion()}.{m.getMinorVersion()}.{m.getTechVersion()}",
                bibliotheques={x: version(x) for x in ("numpy", "pyscipopt", "psutil", "pytest")})
