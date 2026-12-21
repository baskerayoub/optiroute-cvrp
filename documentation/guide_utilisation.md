# Démonstration guidée

## Premier calcul

1. Après installation, lancer `run_app.bat` ou ouvrir `app.R` dans RStudio et utiliser **Run App**. Attendre le premier affichage. Dans la barre supérieure, choisir la petite instance A-n32-k5 et Clarke-Wright.
2. Dans **Données**, repérer le dépôt interne 0, son numéro VRP 1 et sa demande nulle. Les 31 autres sommets sont des clients. Exporter le CSV si nécessaire.
3. Dans **Distances**, vérifier la symétrie. La case du dépôt au premier client vaut 35. Le minimum affiché exclut la diagonale. Faire défiler horizontalement ou rechercher une valeur.
4. Ouvrir **Optimisation**, puis **Lancer l’optimisation**. La barre d'état indique le temps écoulé. Les menus restent utilisables. La sélection courante est verrouillée pendant le calcul.
5. Sur la trace Clarke-Wright, placer le curseur à zéro puis avancer d'une fusion. Examiner la liaison, l'économie et la réduction du nombre de tournées. Déplier la matrice des économies.
6. Dans **Tournées**, activer ou désactiver les identifiants et les flèches. Isoler un véhicule avec la liste. La légende permet aussi de masquer une série. Survoler un client pour afficher la charge et le coût. Vérifier que la liste de chaque tournée commence et finit par 0.

## Comparer les méthodes

Choisir ALNS. Pour une démonstration courte, régler 100 itérations, deux essais et la graine 42. Cocher **Voir les réglages des trois méthodes**, puis choisir 5 s pour SCIP. Cliquer sur **Comparer les trois méthodes**. Les paramètres modifiés n'agissent qu'au clic.

- **Tableau de bord** affiche le résultat de la méthode sélectionnée. Pour ALNS il correspond à la meilleure exécution. La durée est celle de cette graine.
- **Comparaison** distingue la campagne livrée des calculs de la session. Un lancement isolé ne modifie qu'une ligne. Comparer les trois ensemble pour réduire les différences de contexte. Le dernier graphique récapitule toujours les trois tailles du protocole livré.
- **Analyse ALNS** montre le courant et le meilleur coût par itération, le coût de chaque répétition, la diversité et les poids. Avec un seul essai l'écart-type est indéfini. Les poids concernent la trajectoire gagnante. Les deux familles d'opérateurs ont chacune 100 % des tirages.
- **Littérature** sélectionne les travaux correspondant à la taille active. Les liens DOI mènent aux articles. Une différence positive signale une distance plus grande que celle publiée. L'absence d'écart peut signifier une convention incertaine.
- **Modèle mathématique** et **Méthodologie** justifient les contraintes, le calcul des écarts et les limites de comparaison.

## Reproduire la campagne

Pour ALNS utiliser 600 itérations, graine 42, dix exécutions, température 12, refroidissement 0,993, retrait 16 %, réaction 0,25 et patience 350. Pour SCIP utiliser 20 s, 0 % de tolérance, un fil et graine 42. La commande `python python/main.py --benchmark` est préférable pour comparer les ressources des trois tailles, car elle isole chaque mesure. Le bouton de comparaison de Shiny traite seulement l'instance choisie.

**Réinitialiser** restaure les paramètres et les résultats de la campagne pour l'instance active. Les fichiers déjà produits restent disponibles sur disque. **Télécharger les résultats** exporte le résultat sélectionné et la comparaison courante en JSON. Cinq autres boutons exportent les sommets, la matrice, les tournées, la comparaison et la convergence en CSV. Les fichiers reçus par le navigateur suivent ses réglages de téléchargement.

En cas de limite de temps, lire ensemble le statut, l'incumbent et la borne dans **Optimisation**. Une borne nulle est peu informative. Une case vide indique une donnée indisponible. Ne jamais remplacer cette case par le coût CVRPLIB.
