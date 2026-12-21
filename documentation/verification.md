# Rapport de réalisation et de vérification

Campagne du 18 décembre 2026 sur Windows 11, AMD Ryzen 7 PRO 5850U, 16,44 Go de RAM installée dont 6,14 Go disponibles au lancement. L'environnement complet figure dans [conditions.json](../results/conditions.json).

## Contrôles de la version du module R

Le fichier `analyse.R` lit les CSV en dehors de Shiny. Les neuf minima et les trois synthèses ALNS sont calculés avec dplyr. Le test d'intégration compare les statistiques aux résultats Python et contrôle chaque cellule des trois matrices. Il rejoue aussi les fusions et compare les deux courbes ALNS aux colonnes de l'historique. Le cas du rapport vérifie la distance 65 du premier véhicule.

Le parcours Chrome couvre les dix pages, les calculs individuels et comparés ainsi que les six exports. Dans cette version, le test du serveur Shiny est appelé directement. Les paquets utilisés pour l'analyse sont readr 2.2.0, dplyr 1.2.1, ggplot2 4.0.4 et plotly 4.12.1.

## Contrôles de la campagne initiale

| Périmètre | Vérification réellement effectuée | Résultat |
|---|---|---|
| Sources | Lecture du PDF IEEE fourni et de quatre publications CVRP. Contrôle des colonnes expérimentales, des DOI et des tableaux | Neuf résultats publiés, dont trois indicatifs pour l'arrondi |
| Données | Six fichiers VRP et SOL récupérés sur le serveur officiel après redirection. Contrôle de la demande, de la couverture, du nombre de véhicules, des capacités et des distances | 784, 1 763 et 1 015 retrouvés |
| Matrices | Export CSV de chaque matrice et contrôle des conventions EUC_2D | 32 × 32, 80 × 80 et 151 × 151 |
| Python | `python -m pytest tests/` sur l'environnement de développement et sur une copie réinstallée | 38 réussites, aucun échec |
| Vérification exacte | Quatre clients et deux camions, ordre des clients entièrement énuméré | Les trois méthodes trouvent 8, SCIP le prouve |
| Mesures | Exécution séquentielle de trois Clarke-Wright, trois SCIP et trente ALNS | 36 chemins de solution complets contrôlés, aucune violation |
| Persistance | Relecture des 36 solutions et de leurs coûts, des 30 trajectoires, des statistiques par graine et des trois meilleures solutions ALNS | Contrôles réussis |
| Intégration | R a importé le pont par reticulate, exécuté les trois approches, reçu les tournées et lancé un processus callr | Réussi |
| Serveur | `shiny::testServer` vérifie les indicateurs, la matrice, les figures, les tournées et le changement de taille | Réussi après ajout de testthat dans une bibliothèque temporaire |
| Campagne depuis R | Appel réel à `run_benchmark` avec un essai ALNS, dix itérations et une seconde SCIP par instance | Neuf exécutions supplémentaires, exclues des mesures de référence |
| Navigateur | Chrome sans fenêtre, parcours des dix pages, paramètres, comparaison en arrière-plan, lancement individuel, sélection d'un véhicule, remise à zéro, MathJax et changement vers M-n151-k12 | Réussi. Capture [du tableau de bord](tableau_de_bord.png) |
| Exports | Téléchargement puis lecture des CSV clients, distances, tournées, comparaison et convergence et du JSON de résultats | Six fichiers valides |
| Mise en page | Inspection sur écran de 1 440 pixels et contrôle de largeur à 390 pixels | Aucun débordement du corps de page sur le tableau de bord testé |
| Installation | `setup_windows.bat --auto` sur place puis sur une extraction avec nouvel environnement Python. Les paquets R de l'ordinateur étaient déjà disponibles | Deux fins normales |
| Soutenance | 50 questions en français et darija, livret imprimable | 11 pages, contrôle de pagination et lecture visuelle d'un échantillon |

Les bibliothèques utilisées pour l'interface étaient shiny 1.16.0, bslib 0.12.0, DT 0.34.0, plotly 4.12.1, reticulate 1.47.0, callr 3.8.0, commonmark 2.0.0 et jsonlite 2.0.0. L'environnement de test facultatif comprenait aussi Playwright 1.66.1 et testthat 3.3.2.

## Incidents traités

- Le répertoire Windows comporte des caractères arabes. La locale initiale de R ne pouvait pas lire les sources UTF-8. Les lanceurs initialisent désormais la locale avant de charger les modules.
- Le premier parcours automatisé photographiait certaines pages pendant leur chargement. Le cache de compilation est maintenant local à la session et les contrôles attendent la présence effective des éléments.
- Les libellés Plotly restaient actifs lorsque l'option était désactivée. Les propriétés de texte sont maintenant ajoutées seulement si l'utilisateur demande les identifiants.
- Le test facultatif du serveur avait été ignoré lors du premier passage. Il a ensuite été exécuté avec testthat dans une bibliothèque de contrôle séparée.

## Limites à annoncer en soutenance

Sur les trois instances officielles, SCIP a terminé avec `TIME_LIMIT`. Les valeurs conservées viennent du démarrage Clarke-Wright reconnu par le solveur. La borne du petit cas est informative, les deux autres sont nulles. Les temps et les pics de mémoire ne sont pas des constantes reproductibles. L'analyse et les liens vers les articles se trouvent dans [la comparaison scientifique](comparaison_litterature.md).

Google Scholar n'était pas directement consultable et la page IEEE exigeait JavaScript. Le PDF transmis a permis la lecture de l'article. La convention de distance de BLS-PSO ne permet pas de conclure à une comparaison stricte.

Lancement réel par Rscript et utilisation dans Chrome. Les manipulations graphiques dans Spyder et RStudio, le double-clic du lanceur ouvrant le navigateur par défaut, l'installation de R lui-même, d'autres systèmes et une machine totalement privée de réseau n'ont pas été testés. R 4.6.1 a émis des avertissements de compilation de certains paquets sous R 4.6.2, sans échec observé. Le test automatique de réinstallation portait sur le code et les jeux de données de la livraison. Le livret et ce rapport ont été ajoutés à la fin.
