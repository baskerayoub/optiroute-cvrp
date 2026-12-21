# Comparaison avec la littérature scientifique

## Quelle question peut-on poser aux articles ?

Pour un même ensemble de clients et une flotte fixe, de combien notre coût dépasse-t-il celui publié ? Le fichier [des publications](../data/literature_results.csv) donne auteurs, année, titre, revue, DOI, tableau, coût, nature du résultat, temps et convention. Le [croisement intégral](../results/comparaison_litterature.csv) associe à chaque ligne nos trois méthodes. Les nombres de véhicules sont les K des instances et des protocoles. Les tableaux d'articles ne fournissent pas tous les parcours individuels pour refaire le contrôle des charges.

## L'article du professeur

Goel, Singh et Bairwa, [IEEE Access, 2025](https://doi.org/10.1109/ACCESS.2025.3606531), étudient le voyageur de commerce. Dans le PDF fourni, les tableaux 12 à 15, p. 157007, concernent eil51, kroA100, kroA200 et pr1002. La boucle unique du TSP ne modélise ni les capacités ni les retours multiples de notre flotte. Même avec un nombre de villes proche, aucune soustraction de ces distances aux nôtres n'a de sens. Nous retenons le principe des répétitions et la séparation du temps et de la qualité. Le tableau 11 y présente des temps moyens sur 30 exécutions. Notre protocole utilise dix graines ALNS.

La consultation directe de Google Scholar n'a pas abouti et IEEE Xplore a demandé une vérification JavaScript. Le PDF joint a donc été lu localement. Les recherches sur ScienceDirect ont notamment renvoyé des variantes probabilistes ou bi-objectifs, exclues ici. Pour les articles Springer, les textes d'auteurs et les notices universitaires ont permis de croiser les versions. Les tableaux de ScienceAsia et de MDPI ont été consultés chez les éditeurs.

## Résultats expérimentaux retenus

- [Pichpibul et Kawtummachai, 2012](https://www.scienceasia.org/2012.38.n3/scias38_307.pdf), tableau 3, colonne ICW. Les auteurs arrondissent les distances selon TSPLIB. Leur variante améliore la liste des économies par tournoi et conserve la meilleure solution. Elle autorise jusqu'à 10 000 itérations et 1 000 sans amélioration. Leurs temps de 1,261 et 97,353 s ont été obtenus sous Visual Basic 6 sur Core i7 860. Leurs coûts restent accessibles avec la flotte indiquée par les noms des instances puisque la demande totale impose au moins cinq puis dix véhicules.
- [Fukasawa et coll., 2006](https://renatowerneck.wordpress.com/wp-content/uploads/2016/06/fllpruw06-cvrp.pdf), tableau 1 de l'article publié, colonne Our UB. Sur A-n80-k10, Dyn-BCP établit 1 763 en 6 464 s CPU sur Pentium IV 2,4 GHz. L'article combine coupes et génération de colonnes, avec une borne initiale issue de la littérature augmentée d'une unité. Notre SCIP part uniquement de Clarke-Wright. Le [manuscrit antérieur](https://www.researchgate.net/publication/220590043_Robust_Branch-and-Cut-and-Price_for_the_Capacitated_Vehicle_Routing_Problem) précise l'arrondi mais annonce d'autres temps. Le 1 015 de M-n151-k12 au tableau 2 de l'article est dans la colonne des valeurs antérieures, donc exclu de leurs résultats expérimentaux.
- [De Franceschi, Fischetti et Toth, 2006](https://www.researchgate.net/publication/220589389_A_new_ILP-based_refinement_heuristic_for_Vehicle_Routing_Problems), tableaux 1, 2 et 6 du texte déposé. Le raffinement SERR dépend du départ. Sur A-n80-k10, 1 793 avec FJ et 1 780 avec SWEEP coûtent respectivement 2 087,7 et 2 912,4 s CPU. Sur M-n151-k12, la colonne SERR rapporte bien une amélioration expérimentale de 1 016 à 1 015 en 377,4 s, sur Athlon XP 2400+. Le départ, déjà très proche de l'optimum, est un avantage important. La variante suffixée « a » et les essais avec contrainte de durée sont exclus.
- [Ahmed et Sun, 2018](https://www.mdpi.com/1999-4893/11/3/31), tableaux 4 et 8. Les meilleurs coûts BLS-PSO après réglage valent 784, 1 766 et 1 065. Le temps AvgT est une moyenne CPU de 20 essais pour le paramétrage choisi, sur Pentium T4300. Le texte décrit une distance euclidienne sans détailler suffisamment l'arrondi. Les valeurs sont visibles pour information. L'écart relatif à ces résultats est volontairement laissé vide.

## Lecture des écarts

L'écart CVRPLIB divise la différence par la référence. L'écart à la publication divise la différence par le coût publié. Un écart négatif à l'article indique un avantage local sur le coût. Un tiret indique une comparaison non établie. Les résultats ALNS indiqués ci-dessous sont les minima de dix essais.

| Instance | Algorithme publié | Publié | Notre ALNS | Référence | Écart CVRPLIB | Écart article | Auteurs et source |
|---|---|---:|---:|---:|---:|---:|---|
| A-n32-k5 | ICW | 784 | 827 | 784 | 5,48 % | 5,48 % | [Pichpibul et Kawtummachai 2012, tab. 3](https://doi.org/10.2306/scienceasia1513-1874.2012.38.307) |
| A-n80-k10 | ICW | 1772 | 1796 | 1763 | 1,87 % | 1,35 % | [Pichpibul et Kawtummachai 2012, tab. 3](https://doi.org/10.2306/scienceasia1513-1874.2012.38.307) |
| A-n80-k10 | Dyn-BCP | 1763 | 1796 | 1763 | 1,87 % | 1,87 % | [Fukasawa et coll. 2006, tab. 1](https://doi.org/10.1007/s10107-005-0644-x) |
| A-n80-k10 | SERR / FJ | 1793 | 1796 | 1763 | 1,87 % | 0,17 % | [De Franceschi et coll. 2006, tab. 1](https://doi.org/10.1007/s10107-005-0662-8) |
| A-n80-k10 | SERR / SWEEP | 1780 | 1796 | 1763 | 1,87 % | 0,90 % | [De Franceschi et coll. 2006, tab. 2](https://doi.org/10.1007/s10107-005-0662-8) |
| M-n151-k12 | SERR | 1015 | 1049 | 1015 | 3,35 % | 3,35 % | [De Franceschi et coll. 2006, tab. 6](https://doi.org/10.1007/s10107-005-0662-8) |

## Interprétation sur la machine d'essai

Les 36 solutions ont été relues et contrôlées par les coordonnées. Sur les trois tailles, Clarke-Wright est la réponse la plus rapide (environ 1,3, 4,8 et 21 ms). Les dix recherches ALNS réduisent le coût moyen à 827, 1 807,8 et 1 062,3 contre 842, 1 840 et 1 106. La baisse moyenne est la plus forte sur les 150 clients. Sur 31 clients, la dispersion nulle à l'arrivée peut refléter le même bassin d'attraction, le départ commun et la destruction de cinq clients seulement. Elle ne prouve aucune optimalité. Sur 79 clients, l'écart de 33 au record reste inférieur à la différence de 77 au départ. Sur 150 clients, la meilleure graine gagne 57 unités sur Clarke-Wright mais coûte dix essais si on sélectionne après coup. Leur temps cumulé approche 31,1 s, pour 3,11 s par essai.

SCIP atteint sa limite de 20 s dans les trois cas en conservant l'amorce. Sa relaxation donne une borne de 732,51 sur la petite instance, pour un écart interne de 14,95 % contre 7,40 % à la référence. Sur les deux autres, la borne rapportée vaut zéro. L'écart interne est infini et enregistré comme manquant. La formulation à flux et les coupes génériques n'ont pas eu le temps de fermer la relaxation à la racine. Les pics RSS échantillonnés de SCIP sont d'environ 180, 258 et 629 Mo, contre 47 à 48 Mo en moyenne pour ALNS. La possibilité d'une preuve a donc ici un coût mesurable, sans amélioration de l'amorce dans le délai choisi.

Sur cette machine, pour une réponse immédiate Clarke-Wright suffit. Pour réduire la distance en quelques secondes, une exécution ALNS constitue le meilleur compromis observé. Une exigence de preuve justifie un budget SCIP plus long ou des coupes spécialisées. Cette conclusion concerne trois instances, une seule limite et un seul poste. Les durées CPU historiques et nos durées murales, les langages, le matériel, les départs et les réglages diffèrent. Elles ne permettent pas de classer la vitesse intrinsèque des méthodes. Une expérience complémentaire fixerait un budget mural égal par méthode, répéterait les chronométrages et réserverait d'autres instances au réglage.

Le texte analyse la campagne livrée le 18 décembre 2026. Pour une nouvelle campagne, utiliser les CSV recalculés et les paramètres du dossier correspondant.
