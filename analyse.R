# OptiRoute | Ouvrir OptiRoute.Rproj dans RStudio.
# Ce fichier se lit ligne par ligne, sans lancer Shiny ni Python.
library(readr)
library(dplyr)
library(ggplot2)
library(plotly)

# 1. Chaque ligne correspond à un essai sur une instance.
resultats <- read_csv("results/benchmark_results.csv", show_col_types = FALSE)
# Dans la console, essayer head(resultats), dim(resultats) et summary(resultats).

# 2. Mesurer l'écart entre la distance parcourue et la référence CVRPLIB.
mesures <- resultats |>
  filter(realisable, !is.na(distance)) |>
  select(instance, algorithme, seed, distance, reference, temps_s) |>
  mutate(ecart = 100 * (distance - reference) / reference)

# 3. On compare le meilleur résultat de chaque méthode sur chaque instance.
meilleurs <- mesures |>
  summarise(distance_min = min(distance), ecart_min = min(ecart),
            .by = c(instance, algorithme)) |>
  arrange(instance, ecart_min)

# 4. Pour ALNS, la graine change d'un essai à l'autre.
essais_alns <- mesures |> filter(algorithme == "ALNS")
bilan_alns <- essais_alns |>
  summarise(essais = n(), minimum = min(distance), maximum = max(distance),
            moyenne = mean(distance), mediane = median(distance),
            ecart_type = sd(distance), temps_total = sum(temps_s),
            .by = instance)

# 5. Une boîte par instance. Les écarts en % permettent de comparer les tailles.
distribution <- ggplot(essais_alns, aes(x = instance, y = ecart)) +
  geom_boxplot(fill = "lightblue") +
  geom_point(color = "steelblue") +
  labs(x = "Instance", y = "Écart à la référence (%)") +
  theme_minimal()

# 6. Le dernier graphique de la page Comparaison reprend ces barres.
couleurs <- c("Clarke-Wright" = "#098967", "Branch-and-Cut" = "#2563EB", "ALNS" = "#DB7B09")
comparaison_tailles <- plot_ly(data = meilleurs, x = ~instance, y = ~ecart_min,
                               color = ~algorithme, colors = couleurs, type = "bar")

# 7. Exemple du rapport, page 13. Le camion passe par 0, 24, 30 puis 0.
# R commence à la ligne 1. Il faut donc ajouter 1 à chaque identifiant.
tableau <- read_csv("data/matrices/A-n32-k5.csv", show_col_types = FALSE)
matrice <- as.matrix(select(tableau, -sommet))
lignes <- c(0, 24, 30, 0) + 1
aller <- matrice[lignes[1], lignes[2]]
liaison <- matrice[lignes[2], lignes[3]]
retour <- matrice[lignes[3], lignes[4]]
distance_tournee <- sum(aller, liaison, retour)

# Sélectionner ces lignes dans RStudio et les exécuter avec Ctrl + Entrée.
distance_tournee
meilleurs
bilan_alns
distribution
comparaison_tailles
