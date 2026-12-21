# Modèle mathématique du CVRP à flotte fixe

## 1. Définition du problème

Un dépôt expédie des marchandises à plusieurs clients. On cherche les tournées fermées dont la somme des distances est minimale. La distance est exprimée en unités du jeu de données.

## 2. Hypothèses

Un dépôt unique, des demandes entières strictement positives chez les clients, une livraison indivisible et des véhicules identiques. Chaque client est servi une seule fois. Il n'y a ni fenêtre horaire ni durée maximale. Les conventions des séries A et M de CVRPLIB fixent le nombre de tournées non vides. Les fichiers de solution contiennent respectivement 5, 10 et 12 tournées. Cette égalité est commune aux trois méthodes.

## 3. Ensembles et indices

Le dépôt porte l'indice interne \(0\). Les indices \(i,j\) désignent des sommets et \(k\) un véhicule.

\[ C=\{1,\ldots,n\},\quad V=C\cup\{0\},\quad K=\{1,\ldots,m\},\quad A=\{(i,j)\in V^2:i\ne j\}. \]

Il y a donc \(n\) clients et \(m\) véhicules. Toute somme sur des arcs exclut les boucles. Le sommet interne 0 correspond au nœud 1 des trois fichiers VRP.

## 4. Paramètres

\(Q\) est la capacité de chaque camion, \(q_i\) la demande, avec \(q_0=0\). Les coordonnées cartésiennes sont \(a_i,b_i\). La distance \(d_{ij}\) suit la convention EUC_2D.

\[ d_{ij}=\left\lfloor\sqrt{(a_i-a_j)^2+(b_i-b_j)^2}+0{,}5\right\rfloor . \]

On arrondit chaque trajet avant addition. Un trajet de longueur 2,5 vaut 3.

## 5. Variables de décision

\(x_{ijk}\) vaut 1 si le véhicule \(k\) emprunte directement l'arc \((i,j)\), 0 sinon. \(y_{ik}\) indique que ce véhicule sert le client \(i\). \(u_{ik}\) est la quantité cumulée livrée après ce client, nulle en l'absence de visite.

\[ x_{ijk},y_{ik}\in\{0,1\},\qquad u_{ik}\in\mathbb{R}_{+}. \]

Les décisions de parcours et d'affectation sont binaires. Le cumul peut être continu.

## 6. Fonction objectif

\[ \min Z=\sum_{k\in K}\sum_{i\in V}\sum_{j\in V\setminus\{i\}}d_{ij}x_{ijk}. \]

Seuls les trajets empruntés comptent, y compris chaque retour au dépôt.

## 7. Contraintes

**Visite unique et absence de fractionnement**

\[ \sum_{k\in K}y_{ik}=1\quad(i\in C). \]

Un seul camion prend toute la demande de chaque client.

**Conservation du flux des véhicules**

\[ \sum_{j\ne i}x_{ijk}=y_{ik}=\sum_{j\ne i}x_{jik}\quad(i\in C,k\in K). \]

Le camion qui arrive repart. Un camion sans affectation chez ce client ne peut pas y passer.

**Capacité**

\[ \sum_{i\in C} q_i y_{ik}\le Q\quad(k\in K). \]

Pour une capacité de 10, deux demandes de 6 et 5 exigent des véhicules distincts.

**Disponibilité, départ et retour**

\[ \sum_{j\in C}x_{0jk}=1,\qquad\sum_{i\in C}x_{i0k}=1\quad(k\in K). \]

Chaque véhicule disponible part et revient une fois. Ces égalités et la définition de \(K\) imposent exactement \(m\) tournées.

## 8. Élimination des sous-tours

**Contraintes de Miller, Tucker et Zemlin (MTZ)**

\[ q_i y_{ik}\le u_{ik}\le Q y_{ik}\quad(i\in C,k\in K). \]

Le cumul est compris entre la demande servie et la capacité si le véhicule visite le client.

\[ u_{jk}\ge u_{ik}+q_j y_{jk}-Q(1-x_{ijk})\quad(i,j\in C,i\ne j,k\in K). \]

Sur un arc utilisé, le cumul augmente au moins de la demande suivante. Sur un arc inutilisé, la borne précédente satisfait déjà cette inégalité, même si \(j\) est absent. En additionnant les inégalités d'un cycle sans dépôt, on obtiendrait zéro supérieur ou égal à une somme strictement positive. Ce cycle est impossible.

## 9. Interprétation du modèle et équivalence avec SCIP

Le modèle pédagogique distingue les camions. Pour limiter la mémoire et les symétries de permutation, SCIP utilise \(z_{ij}=\sum_k x_{ijk}\) et un flux continu \(f_{ij}\) de marchandise restant à livrer sur l'arc. Un arc ne peut être emprunté deux fois car il touche au moins un client.

\[ z_{ij}\in\{0,1\},\quad f_{ij}\ge 0,\quad \min\sum_{(i,j)\in A}d_{ij}z_{ij}. \]

L'agrégation conserve exactement le coût.

\[ \sum_{j\ne i} z_{ij}=\sum_{j\ne i} z_{ji}=1\quad(i\in C),\qquad \sum_{j\in C}z_{0j}=\sum_{j\in C}z_{j0}=m. \]

Les degrés décrivent les visites et le nombre de véhicules.

\[ \sum_{j\ne i} f_{ji}-\sum_{j\ne i} f_{ij}=q_i\quad(i\in C). \]

Chaque client prélève sa demande. La somme des bilans interdit tout cycle de clients isolé car celui-ci ne reçoit aucune marchandise.

\[ q_jz_{ij}\le f_{ij}\le (Q-q_i)z_{ij}\quad((i,j)\in A),\qquad f_{i0}=0\quad(i\in C). \]

Le camion doit encore servir le prochain client. Il a déjà déposé la demande du sommet quitté et revient vide. Deux clients dont la demande cumulée dépasse la capacité ne peuvent être consécutifs. On supprime ces arcs. Pour deux clients distincts, l'inégalité valide \(z_{ij}+z_{ji}\le1\) écarte aussi les cycles de longueur deux.

**Dans les deux sens.** À partir de tournées MTZ, on oublie les numéros de camion et on charge au départ exactement la somme à livrer. Les reliquats donnent un flux admissible. Réciproquement, les degrés et les bilans décomposent toute solution entière en \(m\) chemins fermés passant par le dépôt. Sur chaque chemin le flux initial est la somme des demandes, au plus \(Q\). On numérote les chemins et on prend les cumuls réellement livrés pour reconstruire \(x,y,u\). Les deux modèles ont les mêmes tournées et le même optimum.
