# Comprendre et défendre les algorithmes

## Le même problème pour trois méthodes

Le voyageur de commerce (TSP) calcule une boucle passant une fois par chaque ville. Le VRP répartit les visites entre plusieurs véhicules. Le CVRP ajoute la capacité de chaque véhicule. Ici chaque camion disponible doit faire une seule tournée non vide. Une tournée est une liste telle que `[0, 4, 8, 0]`, où 0 représente le dépôt. Les coordonnées décrivent un plan abstrait.

Une solution **réalisable** respecte toutes les contraintes. Une solution **optimale** a le plus petit coût parmi toutes les solutions réalisables. Un minimum **local** dépend des modifications autorisées. Aucune inversion d'un segment ne réduit peut-être le coût, alors qu'un échange entre camions y parviendrait. Un minimum **global** résiste à toute autre solution réalisable.

Une méthode exacte peut apporter un certificat d'optimalité si elle termine la preuve. Une heuristique construit rapidement une solution selon des règles. Une métaheuristique organise une recherche entre solutions. Elle peut échapper à certains minima locaux sans apporter en général de certificat.

**Exemple commun.** Le dépôt a pour abscisse 0, quatre clients sont en 1, 2, −1 et −2 sur une droite. Chaque demande vaut 1. Deux camions de capacité 2 doivent servir deux clients chacun. Grouper les clients de droite coûte 1 + 1 + 2 = 4, ceux de gauche également. Le total est 8. Les deux autres partitions en paires coûtent 12. Ce cas est vérifié par énumération des ordres dans les tests.

## 1. Branch-and-Cut

Un MILP est un programme linéaire mixte en nombres entiers. Les variables de parcours sont binaires. Les quantités transportées peuvent être continues. Le [modèle complet](modele_mathematique.md) démontre pourquoi on peut retirer l'indice du véhicule quand les camions sont identiques.

1. `construire` crée les arcs admissibles et les variables. Le flux entrant chez un client moins le flux sortant doit égaler sa demande. Un cycle de clients isolé ne reçoit aucune marchandise et ne peut donc satisfaire une demande positive.
2. `initialiser` transforme une solution Clarke-Wright en parcours et flux. Pour deux livraisons de 3 puis 2, le camion transporte 5, puis 2, puis 0. Cette solution fournit une borne supérieure.
3. **Bounding.** En relâchant les variables binaires entre 0 et 1, on agrandit l'ensemble admissible. Le minimum de cette relaxation est donc une borne inférieure du minimum entier.
4. **Cutting planes.** Une coupe valide exclut des points fractionnaires sans exclure de solution entière admissible. Par exemple, des clients demandant 14 unités pour une capacité 10 nécessitent au moins deux entrées dans leur groupe. Une relaxation à 1,4 entrée est insuffisante. Cet exemple explique le principe. Le programme utilise les séparateurs intégrés de SCIP et renforce explicitement les paires de clients.
5. **Branching.** Si une variable binaire vaut 0,4 dans la relaxation, on peut créer un sous-problème où elle vaut zéro et un autre où elle vaut un. Un nœud dont la borne est au moins le coût de l'incumbent peut être éliminé.
6. `branch_and_cut.resoudre` lit les bornes, le statut, le nombre de nœuds et la meilleure solution. `extraire` suit chaque départ puis vérifie qu'aucun arc ne reste. `verifier` recalcule les coûts indépendamment.

**Interpréter les écarts.** Pour une solution 110, une borne 100 et une référence 105, l'écart interne de SCIP vaut 10 % pour ces bornes positives. L'écart à la référence vaut environ 4,76 %. Si la borne vaut zéro et l'incumbent est positif, on laisse le premier écart indisponible. Le statut `TIME_LIMIT` arrête la recherche et `GAP_LIMIT` indique que la tolérance a été atteinte. La preuve est réservée à `OPTIMAL`. Sans incumbent, aucun coût n'est produit.

**Choix et limites.** La formulation agrégée utilise au plus deux variables par arc orienté, soit un ordre quadratique en nombre de sommets. L'arbre de recherche peut néanmoins croître très vite. Fixer la durée, la tolérance relative, la graine et le maximum de fils avant le calcul. La force de la relaxation compte autant que la taille. La valeur scientifique propre à cette méthode est la borne, même lorsque le coût ne progresse plus.

## 2. Clarke-Wright parallèle

La méthode des économies vient de [Clarke et Wright, 1964](https://doi.org/10.1287/opre.12.4.568). Si une tournée termine chez \(i\) et une autre commence chez \(j\), la fusion remplace deux trajets via le dépôt par un trajet direct.

\[ S_{ij}=d_{i0}+d_{0j}-d_{ij}. \]

Avec 8, 7 et 4 unités de distance, on économise 11. Si les charges sont 5 et 4 pour une capacité de 10, c'est possible. Avec 7 et 4, la fusion est refusée.

1. `clarke_wright.resoudre` crée une tournée par client. Cette étape intermédiaire peut dépasser la flotte disponible.
2. Calculer toutes les économies et trier les paires par ordre décroissant. Les égalités sont départagées par l'ordre croissant des indices. Plusieurs tournées se construisent en parallèle logique.
3. Vérifier que les clients sont aux extrémités de deux tournées distinctes et que la somme des charges est admissible. Inverser les listes si nécessaire. Cette inversion préserve le coût interne grâce à la symétrie.
4. Fusionner, mettre à jour les propriétaires et les charges. Cesser en atteignant exactement la flotte. Le journal permet de rejouer chaque opération.
5. Si trop de tournées subsistent, `reparer` essaie de vider les plus petites. Les clients sont replacés par demandes décroissantes à la position admissible la moins coûteuse. En cas d'impasse, on reconstruit en répartissant d'abord un client par camion, puis selon la proximité, l'équilibrage ou le remplissage. C'est un ajout à l'heuristique standard. Un échec ne démontre aucune impossibilité du CVRP.

Le tri de toutes les paires demande un ordre de \(n^2\log n\) comparaisons et la matrice un stockage quadratique. L'algorithme est rapide et explicable. Il ne remet pas en cause ses fusions précoces. La réparation, inutilisée dans les trois mesures livrées, peut être plus coûteuse.

## 3. ALNS

La recherche adaptative à grands voisinages reprend le principe de [Ropke et Pisinger, 2006](https://doi.org/10.1287/trsc.1050.0135). Leur problème d'origine comporte enlèvements, livraisons et fenêtres de temps. Nous en adaptons les mécanismes au CVRP simple.

1. `alns.resoudre` démarre sur une nouvelle exécution de Clarke-Wright, réparation comprise. La solution courante et la meilleure solution sont initialement identiques. Chaque trajectoire a son propre générateur pseudo-aléatoire.
2. Tirer un opérateur de destruction et un de réparation. Dans chaque famille, la probabilité de l'opérateur est son poids divisé par la somme des poids. Les poids initiaux valent 1.
3. `detruire` retire une fraction arrondie des clients. Le mode aléatoire tire sans remise. Le mode coût marginal cible les clients dont le retrait économise le plus sur la solution initiale de l'itération. La proximité privilégie une petite distance à un client pivot et une demande voisine, avec un coefficient de 0,3 sur l'écart de demande.
4. `reconstruire` évalue les positions admissibles dans chaque véhicule. Entre \(a\) et \(b\), le surcoût d'insérer \(i\) vaut \(d_{ai}+d_{ib}-d_{ab}\). Il est recalculé seulement pour la tournée modifiée. Si le nombre de clients restants égale le nombre de tournées vides, seules ces dernières peuvent recevoir un client.
5. Le mode glouton choisit le surcoût minimal. Pour des offres triées 2, 7, 11 dans trois camions, le regret 2 vaut 7 − 2 = 5. Le regret 3 vaut (7 − 2) + (11 − 2) = 14. Le client au plus grand regret passe en premier car perdre sa meilleure place coûterait cher. Les clients avec moins d'options que l'ordre de regret sont prioritaires.
6. `deux_opt` essaie les inversions de segments à l'intérieur de chaque tournée jusqu'à ne plus trouver de diminution. Les charges restent identiques. Chaque candidat complet est contrôlé. Un candidat incomplet ou incorrect est rejeté.
7. Le recuit simulé accepte toute amélioration. Pour une dégradation \(\Delta>0\) et une température \(T\), la probabilité d'acceptation est \(\exp(-\Delta/T)\). Passer de 100 à 105 avec \(T=10\) a environ 60,7 % de chances d'être accepté. Le record reste 100. La température est multipliée à chaque tour par le refroidissement.
8. Les deux opérateurs reçoivent 10 points pour un record, 4 pour une autre amélioration, 1 pour une autre acceptation et 0 sinon. Toutes les 25 itérations et en fin de calcul, pour les opérateurs utilisés, on combine ancien poids et score moyen du segment.

\[ w_{\mathrm{nouveau}}=\max(0{,}05,(1-\rho)w_{\mathrm{ancien}}+\rho\,\overline{s}). \]

Une réaction \(\rho=0{,}25\) donne 25 % d'influence au nouveau score. Le plancher conserve une possibilité de sélection. Une forte destruction diversifie mais rend le placement plus difficile. L'arrêt intervient au plafond d'itérations ou après la patience sans nouveau record, désactivée à zéro. Les coûts d'insertion, les inversions et les répétitions expliquent la durée supérieure à la construction gloutonne.

## 4. De l'algorithme à l'écran

`data_parser.charger` lit seulement le problème. `metrics.mesurer` reçoit la solution et lui associe ensuite la référence. Les fichiers SOL ne sont utilisés que pour validation. Pour les candidats ALNS le contrôle de coût passe par la matrice. Les résultats finaux sont recalculés à partir des coordonnées et de l'arrondi par arc.

R utilise reticulate pour importer le module Python. Une liste de dictionnaires devient une liste R et les vecteurs numériques sont convertis automatiquement. L'indice interne 0 du dépôt devient la ligne 1 dans R. Les données restent dans leurs coordonnées d'origine.

Dans Shiny, `reactive` conserve un calcul tant que ses dépendances ne changent pas. `observeEvent` réagit au clic, démarre un processus R avec callr et y initialise reticulate. Un observateur contrôle sa fin sans bloquer l'interface. Les résultats sont stockés par instance et méthode dans `reactiveValues`. Les sorties `renderPlotly`, `renderDT` et `renderUI` se recalculent alors. Seuls des nombres, chaînes et listes ordinaires passent entre processus. Les fichiers JSON et CSV servent à reproduire et conserver les expériences.
