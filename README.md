# OptiRoute — Optimisation des tournées CVRP

**Étude comparative des méthodes exactes, heuristiques et métaheuristiques pour la résolution du problème de tournées de véhicules avec contraintes de capacité (CVRP).**

Quelle méthode offre le meilleur compromis entre qualité, durée et ressources selon la taille du problème ? L'application R Shiny exécute les méthodes Python via reticulate. La première ouverture présente la campagne enregistrée. Le bouton **Lancer l’optimisation** effectue une nouvelle résolution locale.

## Commencer par le cours de R

Ouvrir **OptiRoute.Rproj** dans RStudio puis **analyse.R**. Le projet fixe le bon répertoire de travail. Pour cette partie, les fichiers CSV fournis suffisent. On peut étudier les résultats sans démarrer le tableau de bord ni installer Python.

Si nécessaire, installer une fois les paquets avec `install.packages(c("readr", "dplyr", "ggplot2", "plotly"))`. Utiliser R 4.3 ou plus récent et dplyr 1.1 ou plus récent. Sélectionner les blocs de `analyse.R` dans l'ordre et les lancer avec **Ctrl + Entrée**. On peut aussi exécuter ces lignes dans la console.

```r
source("analyse.R", encoding = "UTF-8")
head(resultats)
meilleurs
bilan_alns
distribution
comparaison_tailles
distance_tournee
```

| Partie du cours | Application dans le projet | Résultat à vérifier |
|---|---|---|
| Introduction, p. 21–41 et 58–60 | Vecteurs, indices, matrice, moyenne, médiane et écart-type | Le trajet 0 → 24 → 30 → 0 mesure 25 + 24 + 16 = 65. |
| Tidyverse, p. 4–13 | `read_csv`, `filter`, `select`, `mutate`, `summarise`, `.by`, `arrange` et `\|>` | 36 essais, 9 couples instance et méthode, 3 bilans ALNS. |
| Packages et visualisation, p. 8–26 | `ggplot`, `aes`, `geom_histogram`, `geom_boxplot`, `geom_point`, `labs` et `theme_minimal` | Sur les 31 clients, les dix coûts finaux valent 827. La boîte est aplatie. |
| Visualisation avancée, p. 4–10 et 31–36 | Carte de chaleur, nuage de points et diagramme en barres Plotly | Sur les 79 clients, le meilleur écart ALNS est de 1,87 %. |

**Pour lire le reste du code**, commencer par les graphiques de `R/plots.R`. La page Comparaison utilise directement le graphique `comparaison_tailles` de `analyse.R`. Les résultats d'une nouvelle session restent séparés des mesures enregistrées.

Les éléments spécifiques à l'application dépassent les quatre supports. `R/ui.R` décrit les dix pages et `R/server.R` actualise les résultats avec Shiny. `R/helpers.R` met en forme les tableaux DT. `R/python_connection.R` isole la liaison avec Python et les calculs en arrière-plan. `app.R` assemble ces parties.

## Démarrage sous Windows

[Aperçu du tableau de bord](documentation/tableau_de_bord.png) · [Livret imprimable de soutenance](documentation/soutenance.pdf)

1. Extraire **tout** le ZIP. Ouvrir le dossier `CVRP_Project` dans un emplacement accessible en écriture. Conserver les sous-dossiers ensemble.
2. Installer [Python](https://www.python.org/downloads/windows/) 64 bits. La version utilisée est 3.14.7. Cocher l'ajout de Python au PATH. Vérifier avec `python --version`. Utiliser de préférence Python 3.14 pour reproduire l'environnement.
3. Installer [R pour Windows](https://cran.r-project.org/bin/windows/base/) 64 bits puis [RStudio Desktop](https://posit.co/download/rstudio-desktop/). R 4.6.1 a été utilisé. Le script recherche Rscript dans le PATH, Program Files et le dossier des programmes locaux.
4. Avec une connexion Internet pour les dépendances, double-cliquer sur `setup_windows.bat`. Ce script crée `.venv` si nécessaire, installe les dépendances, complète les fichiers manquants, revalide les références et lance les tests. Il n'installe pas Python ou R à votre place.
5. Double-cliquer sur `run_app.bat`. Garder la console ouverte. Arrêter avec Ctrl+C. Les données, les séries mesurées, les styles et MathJax sont locaux. Seuls les liens bibliographiques et la récupération de données absentes demandent ensuite Internet.

### Installation manuelle

Exécuter depuis la racine du dossier extrait, dans l'invite de commandes Windows. Les commandes Rscript supposent que le dossier bin de R figure dans le PATH.

```bat
python -m venv .venv
call .venv\Scripts\activate.bat
python -m pip install -r requirements.txt
Rscript install_packages.R
python python/download_data.py
python -m python.data_parser
python python/main.py
python -m pytest tests/
Rscript tests/test_integration.R
Rscript -e "shiny::runApp('app.R')"
```

Dans PowerShell, on peut toujours utiliser `.\.venv\Scripts\python.exe` à la place de `python`, sans modifier la stratégie d'exécution. Le fichier `requirements.txt` fixe NumPy, PySCIPOpt, psutil et pytest. Le binaire PySCIPOpt utilisé inclut SCIP. Si Rscript est absent du PATH, le lancement automatique utilise `trouver_r.bat`. Pour une console manuelle avec un chemin multilingue, faire `set LC_ALL=French_France.UTF-8` dans cmd avant Rscript.

### RStudio, reticulate et Spyder

- Dans RStudio, ouvrir `app.R`, puis **Run App**. Pour une console, choisir le dossier contenant `app.R` comme répertoire de travail et lancer `shiny::runApp("app.R")`. Si un autre Python est déjà actif, redémarrer R avec Ctrl+Maj+F10.
- `R/python_connection.R` fixe `RETICULATE_PYTHON` avant la première initialisation, vérifie `py_config()` et importe `python.shiny_bridge` depuis le projet. Une copie de la configuration s'exécute dans le processus R de calcul. Aucun serveur Python ni échange par requête HTTP entre R et Python.
- Dans Spyder, choisir le répertoire `CVRP_Project` et l'interpréteur `.venv\Scripts\python.exe` dans les préférences Python. Si Spyder le demande, installer dans cet environnement la version de `spyder-kernels` indiquée par votre version de Spyder. Cette dépendance de l'éditeur est facultative. Redémarrer le noyau, ouvrir `python/main.py` et utiliser F5 sans argument, ou définir les arguments dans la configuration d'exécution. Dans la console, `from python.shiny_bridge import run_alns` puis `run_alns("A-n32-k5", 100, 42)["distance"]` lance un essai.
- Le panneau permanent en haut sélectionne l'instance et l'algorithme. La page **Optimisation** expose les paramètres. Le [guide](documentation/guide_utilisation.md) propose une démonstration de soutenance.

## Commandes reproductibles

Après activation de l'environnement, les commandes suivantes calculent une solution puis, à la demande, une nouvelle campagne. Les résultats interactifs et les nouvelles campagnes sont isolés par date dans `results/sessions` et `results/campagnes`.

```bat
python python/main.py
python python/main.py --instance A-n80-k10 --methode ALNS --iterations 600
python python/main.py --instance A-n32-k5 --methode Branch-and-Cut --limite 20
python python/main.py --instance M-n151-k12 --methode Tous
python python/main.py --benchmark
```

Le module bas niveau `python -m python.benchmark` régénère les mesures **dans le dossier de référence du projet**. Le réserver à une copie de travail. Exécuter ensuite `python -m python.comparaison` pour actualiser le rapprochement des articles. Le rapport écrit décrit la campagne livrée.

### Contrôles

`python -m pytest tests/` couvre les données, le calcul des coûts, les rejets, les statuts et les résultats enregistrés. `Rscript tests/test_integration.R` contrôle les statistiques, les trois matrices, les courbes, les fusions, le pont Python, le calcul isolé et le serveur Shiny. Pour reproduire le parcours navigateur avec Chrome installé, lancer les commandes suivantes dans deux consoles depuis la racine, la seconde avec l'environnement Python activé.

```bat
Rscript -e "shiny::runApp('app.R',host='127.0.0.1',port=4893,launch.browser=FALSE)"
```

```bat
python -m pip install playwright
python tests/parcours_chrome.py
```

## Résultats de la campagne livrée

| Instance | Clients | Flotte fixe | Capacité | Demande | Optimum CVRPLIB | Clarke-Wright | SCIP à la limite | ALNS min. | ALNS moy. | Écart du min. |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A-n32-k5 | 31 | 5 | 100 | 410 | 784 | 842 | 842 | 827 | 827 | 5,48 % |
| A-n80-k10 | 79 | 10 | 100 | 942 | 1 763 | 1 840 | 1 840 | 1 796 | 1 807,8 | 1,87 % |
| M-n151-k12 | 150 | 12 | 200 | 2 235 | 1 015 | 1 106 | 1 106 | 1 049 | 1 062,3 | 3,35 % |

Les 36 solutions sont réalisables. Les trois arrêts de SCIP sont des limites de temps, **aucune preuve locale sur les trois instances**. ALNS donne la plus courte distance mesurée par taille, Clarke-Wright le temps minimal. Le coût de référence vient uniquement de [CVRPLIB](https://galgos.inf.puc-rio.br/cvrplib/en/instances). L'ancien commentaire à 1 053 dans M-n151-k12 est conservé dans le fichier original. Le registre courant et les tournées officielles donnent 1 015.

### Protocole et limites

- Flotte fixe, même matrice EUC_2D et validation unique. Le dépôt interne 0 correspond au nœud VRP 1. Les identifiants du fichier SOL suivent les indices internes. Chaque coût est recalculé par coordonnées avant d'être retenu.
- `results/conditions.json` décrit la machine et les paramètres. Les mesures utilisent un processus Python neuf par essai, exécuté en séquence. `perf_counter` inclut l'initialisation algorithmique, la réparation, la construction du modèle et la validation. Les imports, la lecture, la construction commune de la matrice, la sérialisation et le démarrage du processus sont hors mesure.
- RSS du processus en Mo décimaux, sondée par psutil toutes les 10 ms avec relevés initial et final. Le pic est une estimation basse, surtout sur les essais de quelques millisecondes. `rss_initial_mo` permet de voir le socle du processus. Dans Shiny, le RSS inclut R et les bibliothèques déjà chargées.
- SCIP reçoit une amorce Clarke-Wright recalculée et 20 s de temps solveur, tolérance nulle, un fil, graine 42, plafond mémoire SCIP de 2 048 Mo. Le temps solveur a sa propre granularité sous Windows. La durée murale incluant le modèle peut être légèrement inférieure ou supérieure au réglage. Les paramètres de fils limitent SCIP et le solveur linéaire, sans garantir un traitement parallèle des nœuds.
- ALNS effectue dix exécutions par taille, graines 42 à 51. Chaque exécution est limitée à 600 itérations ou 350 sans amélioration. La température initiale vaut 12, le refroidissement 0,993, le retrait 16 % et la réaction 0,25. Les statistiques portent sur les meilleures solutions finales par graine. L'écart-type est celui d'échantillon. Le coût d'un minimum sélectionné sur dix essais doit être rapproché du temps cumulé.
- L'écart à la référence est `100 × (Z − référence) / référence`. Le champ `gap_scip_pct` provient de `getGap()` et confronte les bornes internes. Les coûts et bornes indisponibles ou infinis sont vides dans les CSV, nuls au sens `null` en JSON et affichés « — ». Un arrêt sans incumbent ne constitue pas une preuve d'irréalisabilité.

## Organisation et lecture

- `data/` contient les six originaux, leur provenance, le registre vérifié, les matrices et neuf lignes expérimentales issues de quatre publications CVRP.
- `python/` regroupe les solveurs, la validation, la métrologie et l'interface. `app.R`, `R/` et `www/` forment l'application. La distribution locale MathJax 3.2.2 conserve sa licence Apache dans `www/mathjax/LICENSE`.
- `results/benchmark_results.csv` et `.json` regroupent les 36 mesures. `alns_statistics.csv`, `routes/` et `convergence/` contiennent les synthèses, chemins et trajectoires. `comparaison_litterature.csv` contient les 27 rapprochements.
- [Modèle mathématique](documentation/modele_mathematique.md) · [Algorithmes](documentation/explication_algorithmes.md) · [Analyse scientifique](documentation/comparaison_litterature.md) · [Bibliographie](documentation/references.bib) · [Soutenance en français et darija](documentation/questions_soutenance.md) · [Rapport de vérification](documentation/verification.md).

## Résolution des erreurs fréquentes

| Symptôme | Action |
|---|---|
| Python introuvable ou binaire SCIP absent | Vérifier Python 3.14 x64 avec `where python`. Relancer l'installation dans un dossier neuf si le projet a été déplacé avec son environnement. |
| Rscript introuvable | Ajouter le répertoire bin de R au PATH ou utiliser les fichiers BAT. Installer R en plus de RStudio. |
| Interpréteur différent dans reticulate | Redémarrer R, ouvrir le projet puis lancer directement l'application. Ne pas initialiser un autre Python avant le pont. |
| Caractères illisibles ou fichier R introuvable | Ouvrir en UTF-8 et utiliser les lanceurs fournis. Vérifier le répertoire de travail et que les fichiers OneDrive sont disponibles localement. |
| Table ou figure absente au démarrage | Attendre la fin du premier chargement, consulter la console R et relancer `install_packages.R` en cas de paquet absent. |
| Aucune borne informative ou arrêt de SCIP | Lire le statut et augmenter la durée si le budget le permet. Une tournée réalisable ne certifie pas l'optimum. |
| Résultat ALNS variable | Fixer la graine, les versions, le nombre d'essais et tous les paramètres. Le temps et la mémoire restent variables. |
| Téléchargement indisponible | Les six fichiers sont fournis. Pour les restaurer, réextraire le ZIP ou relancer `python python/download_data.py` avec Internet. |
