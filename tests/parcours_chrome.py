"""Essai facultatif sur une application lancée, avec Playwright et Google Chrome."""
import csv
import json
import sys
from tempfile import TemporaryDirectory
from pathlib import Path
from playwright.sync_api import sync_playwright

adresse = sys.argv[1] if len(sys.argv)>1 else "http://127.0.0.1:4893/"
with sync_playwright() as moteur, TemporaryDirectory() as espace:
    navigateur = moteur.chromium.launch(channel="chrome", headless=True)
    page = navigateur.new_page(viewport={"width":1440, "height":960}, accept_downloads=True)
    erreurs = []
    page.on("pageerror", lambda e: erreurs.append(str(e)))
    page.goto(adresse, timeout=90000)
    page.wait_for_selector("#plan .main-svg", timeout=60000)

    def ouvrir(n, selecteur):
        page.locator(f'nav [data-page="{n}"]').click()
        page.wait_for_selector(selecteur, timeout=60000)
        assert not page.locator(".page.visible .shiny-output-error").count()
        print("Page", n, "affichée", flush=True)

    def exporter(identifiant, n):
        with page.expect_download(timeout=30000) as e:
            page.locator("#"+identifiant).click()
        f = Path(espace) / e.value.suggested_filename
        e.value.save_as(f)
        if f.suffix == ".csv":
            with f.open(encoding="utf-8-sig") as flux:
                lignes = list(csv.reader(flux))
            assert len(lignes)==n+1 and len(lignes[0])>1, (identifiant, len(lignes))
        else:
            x = json.loads(f.read_text("utf-8-sig"))
            assert x["resultat"]["realisable"] and len(x["comparaison"])==3
        print("Export vérifié", identifiant, flush=True)

    ouvrir(2,"#clients tbody td")
    exporter("csv_donnees",32)
    ouvrir(3,"#matrice tbody td")
    exporter("csv_matrice",32)
    ouvrir(4,"#synthese tbody td")
    page.locator("#tous_reglages").check()
    for k,v in dict(iterations=30,graine=25,essais=2,limite=1).items():
        page.locator("#"+k).fill(str(v))
    page.locator("#limite").blur()
    page.wait_for_timeout(800)
    page.locator("#comparer").click()
    page.wait_for_selector("#progression .statut", timeout=20000)
    page.wait_for_selector("#progression .vert,#progression .rouge", timeout=100000)
    assert page.locator("#progression .vert").count(), page.locator("#progression").inner_text()
    page.wait_for_function("document.querySelector('#sous_titre').innerText.includes('Session actuelle')")
    exporter("json_calcul",0)
    ouvrir(5,"#vehicules tbody td")
    page.select_option("#vehicule","1")
    page.wait_for_function("document.querySelector('#grand_plan .js-plotly-plot, #grand_plan.js-plotly-plot')?.data?.length<=3")
    exporter("csv_tournees",5)
    ouvrir(6,"#comparatif tbody td")
    exporter("csv_comparatif",3)
    ouvrir(7,"#repetitions tbody td")
    exporter("csv_historique",31)
    ouvrir(8,"#publications tbody a")
    ouvrir(9,"#page9 mjx-container svg")
    assert not page.locator("#page9 [data-mml-node=merror]").count()
    assert page.locator("#page9 mjx-container[display=true]").count()>=10
    ouvrir(10,"#references a")
    page.select_option("#algo","Clarke-Wright")
    ouvrir(4,"#fusion .main-svg")
    page.locator("#lancer").click()
    page.wait_for_selector("#progression .attente")
    page.wait_for_selector("#progression .vert",timeout=90000)
    page.locator("#reset").click()
    page.select_option("#instance","M-n151-k12")
    ouvrir(1,"#plan .main-svg")
    page.wait_for_function("document.querySelector('#fiche').innerText.includes('150')")
    page.set_viewport_size({"width":390,"height":844})
    page.wait_for_timeout(1800)
    assert page.evaluate("document.body.scrollWidth<=390")
    assert not erreurs, erreurs
    navigateur.close()
    print("Parcours Chrome terminé.")
